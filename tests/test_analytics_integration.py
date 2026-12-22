"""Opt-in PostgreSQL tests; fixtures exist only in pg_temp, never in raw/marts."""
import os
import re
from decimal import Decimal
from pathlib import Path

import pytest
from psycopg import sql

from src.analytics.engine import SQL_DIR, collect, execute_query, technical_failures
from src.database.connection import get_connection

pytestmark = pytest.mark.skipif(
    os.environ.get("SHOPFLOW_RUN_ANALYTICS_INTEGRATION") != "1",
    reason="Set SHOPFLOW_RUN_ANALYTICS_INTEGRATION=1 for isolated PostgreSQL fixtures",
)


@pytest.fixture(scope="module")
def fixture_db():
    with get_connection() as connection:
        for table in ("fact_orders", "fact_order_items", "fact_payments",
                      "dim_customers", "dim_products", "dim_sellers", "dim_date"):
            connection.execute(sql.SQL("CREATE TEMP TABLE {} (LIKE marts.{})").format(
                sql.Identifier(table), sql.Identifier(table)))
        connection.execute("""INSERT INTO pg_temp.dim_customers(customer_id,customer_unique_id)
            VALUES ('c1','u1'),('c2','u1'),('c3','u2')""")
        connection.execute("""INSERT INTO pg_temp.dim_products(product_id,product_category_name)
            VALUES ('p1','cat1'),('p2','cat2')""")
        connection.execute("""INSERT INTO pg_temp.dim_sellers(seller_id,seller_state)
            VALUES ('s1','SP')""")
        connection.execute("""INSERT INTO pg_temp.dim_date(date_id)
            SELECT d::date FROM generate_series('2020-01-01'::date,'2020-05-31'::date,'1 day') d""")
        connection.execute("""INSERT INTO pg_temp.fact_orders
            (order_id,customer_id,purchase_date,order_status,order_total,delivery_days,delivery_delay_days)
            VALUES ('a','c1','2020-01-15','delivered',110,5,2),
                   ('b','c2','2020-03-10','shipped',50,NULL,NULL),
                   ('c','c3','2020-03-20','delivered',NULL,NULL,NULL),
                   ('d','c1','2020-04-10','delivered',20,3,0),
                   ('e','c1','2020-05-10','delivered',100,2,-1)""")
        connection.execute("""INSERT INTO pg_temp.fact_order_items
            (order_id,order_item_id,product_id,seller_id,price,freight_value,total_item_value)
            VALUES ('a',1,'p1','s1',60,5,65),('a',2,'p2','s1',40,5,45),
                   ('b',1,'p1','s1',50,0,50),('d',1,'p1','s1',20,0,20),
                   ('e',1,'p2','s1',100,0,100)""")
        connection.execute("""INSERT INTO pg_temp.fact_payments
            (order_id,payment_sequential,payment_type,payment_installments,payment_value)
            VALUES ('a',1,'credit_card',3,60),('a',2,'voucher',1,50),
                   ('b',1,'boleto',1,40),('d',1,'boleto',1,25),('e',1,'boleto',1,100)""")
        connection.execute("CREATE TEMP TABLE only_null_orders AS SELECT * FROM pg_temp.fact_orders WHERE order_id='c'")
        connection.execute("CREATE TEMP TABLE empty_orders AS SELECT * FROM pg_temp.fact_orders WHERE false")
        connection.commit()
        connection.read_only = True
        yield connection
        connection.rollback()


def query(connection, name):
    statement = (SQL_DIR / (name + ".sql")).read_text(encoding="utf-8")
    # All marts references are explicit; pg_temp does not depend on search_path.
    return execute_query(connection, statement.replace("marts.", "pg_temp."))["rows"]


def test_kpis_basket_nulls_customers_and_no_fanout(fixture_db):
    result = query(fixture_db, "kpi_summary")[0]
    assert result["total_orders"] == 5
    assert result["basket_denominator"] == 4
    assert result["gross_order_value_brl"] == Decimal("280")
    assert result["average_basket_brl"] == Decimal("70")
    assert result["distinct_customers"] == 2
    assert result["ordered_items"] == 5
    assert result["recorded_payments_brl"] == Decimal("275")
    assert result["multiple_payment_orders"] == 1


def test_late_rate_uses_only_delivered_known_delay(fixture_db):
    result = query(fixture_db, "delivery")[0]
    assert result["delivered_orders"] == 4
    assert result["late_rate_denominator"] == 3
    assert result["late_orders"] == 1
    assert result["late_rate_pct"] == pytest.approx(Decimal(100) / 3)
    assert result["average_positive_delay_days"] == 2


def test_calendar_empty_month_growth_and_boundary_months(fixture_db):
    rows = query(fixture_db, "monthly")
    assert len(rows) == 5
    assert rows[1]["orders"] == 0
    assert rows[1]["gross_order_value_brl"] == 0
    assert rows[1]["average_basket_brl"] is None
    assert rows[0]["growth_pct"] is None
    assert rows[2]["growth_pct"] is None  # previous month has zero amount
    assert rows[3]["growth_pct"] == Decimal("-60")
    assert rows[4]["growth_pct"] is None  # extraction boundary


def test_financial_reconciliation_preserves_real_differences(fixture_db):
    row = query(fixture_db, "financial_summary")[0]
    assert row["comparable_orders"] == 4
    assert row["equal_orders"] == 2
    assert row["overpaid_orders"] == 1
    assert row["underpaid_orders"] == 1
    assert row["orders_without_items"] == 1
    assert row["orders_without_payments"] == 1
    assert row["global_difference_brl"] == -5
    assert row["comparable_difference_brl"] == -5


def test_multiple_payments_are_not_installments(fixture_db):
    distribution = {r["payments"]: r["orders"] for r in query(fixture_db, "multiple_payments")}
    assert distribution == {1: 3, 2: 1}


@pytest.mark.parametrize("table,total", [("only_null_orders", 1), ("empty_orders", 0)])
def test_empty_or_unknown_basket_has_no_false_zero(fixture_db, table, total):
    statement = (SQL_DIR / "kpi_summary.sql").read_text(encoding="utf-8")
    statement = statement.replace("marts.", "pg_temp.").replace("pg_temp.fact_orders", "pg_temp." + table)
    result = execute_query(fixture_db, statement)["rows"][0]
    assert result["total_orders"] == total
    assert result["basket_denominator"] == 0
    assert result["average_basket_brl"] is None
    assert result["gross_order_value_brl"] is None
    assert result["late_rate_pct"] is None


def test_product_and_seller_amounts_exclude_freight(fixture_db):
    assert query(fixture_db, "top_products")[0]["item_amount_brl"] == 140
    assert query(fixture_db, "sellers")[0]["item_amount_brl"] == 270
    assert [r["gross_order_value_brl"] for r in query(fixture_db, "quarterly")] == [160, 120]


@pytest.mark.parametrize("name", ["yearly", "quarterly", "top_products", "categories",
                                  "top_categories", "sellers", "top_sellers", "seller_states",
                                  "orders_by_status", "payments_by_type", "financial_exceptions"])
def test_other_queries_execute_and_rerun_identically(fixture_db, name):
    assert query(fixture_db, name) == query(fixture_db, name)


def test_real_warehouse_controls_are_read_only():
    with get_connection() as connection:
        results, metadata = collect(connection)
    assert technical_failures(results) == []
    assert metadata["read_only"] == "on"
    assert metadata["isolation"] == "repeatable read"


def test_warehouse_bootstrap_twice_only_on_temporary_objects():
    root = SQL_DIR.parent.parent
    with get_connection() as connection:
        def temporary_script(name):
            content = (root / "sql" / name).read_text(encoding="utf-8")
            content = re.sub(r"^BEGIN;|^COMMIT;|^CREATE SCHEMA IF NOT EXISTS \w+;",
                             "", content, flags=re.MULTILINE)
            for schema in ("raw", "staging", "marts"):
                content = content.replace(schema + ".", "pg_temp.")
            return content

        connection.execute(temporary_script("create_raw_tables.sql"))
        connection.execute("""INSERT INTO pg_temp.orders SELECT * FROM raw.orders
            ORDER BY order_id LIMIT 3""")
        copy_conditions = {
            "customers": "customer_id IN (SELECT customer_id FROM pg_temp.orders)",
            "order_items": "order_id IN (SELECT order_id FROM pg_temp.orders)",
            "payments": "order_id IN (SELECT order_id FROM pg_temp.orders)",
            "reviews": "order_id IN (SELECT order_id FROM pg_temp.orders)",
            "products": "product_id IN (SELECT product_id FROM pg_temp.order_items)",
            "sellers": "seller_id IN (SELECT seller_id FROM pg_temp.order_items)",
            "category_translation": "product_category_name IN (SELECT product_category_name FROM pg_temp.products)",
        }
        for table, condition in copy_conditions.items():
            # Fixed identifiers and predicates controlled by this test, never user input.
            connection.execute("INSERT INTO pg_temp." + table + " SELECT * FROM raw."
                               + table + " WHERE " + condition)
        connection.execute(temporary_script("create_staging_views.sql"))
        bootstrap = temporary_script("create_marts.sql")
        connection.execute(bootstrap)
        before = connection.execute("SELECT * FROM pg_temp.fact_orders ORDER BY order_id").fetchall()
        assert len(before) == 3
        assert connection.execute("SELECT count(*) FROM pg_temp.dim_date").fetchone()[0] == 1827
        # Reapply every script: Raw data survives and populated Marts are not reloaded.
        connection.execute(temporary_script("create_raw_tables.sql"))
        connection.execute(temporary_script("create_staging_views.sql"))
        connection.execute(bootstrap)
        assert before == connection.execute("SELECT * FROM pg_temp.fact_orders ORDER BY order_id").fetchall()
        checks = (SQL_DIR / "quality_checks.sql").read_text(encoding="utf-8")
        for schema in ("raw", "staging", "marts"):
            # Raw tables and fact/dimension tables have different names within pg_temp.
            checks = checks.replace(schema + ".", "pg_temp.")
        rows = execute_query(connection, checks)["rows"]
        assert all(r["failures"] == 0 for r in rows)
        persistence = connection.execute("""SELECT DISTINCT relpersistence FROM pg_class
            WHERE relnamespace=pg_my_temp_schema() AND relkind IN ('r','v')""").fetchall()
        assert persistence == [("t",)]
