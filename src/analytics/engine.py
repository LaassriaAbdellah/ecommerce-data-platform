"""Execute versioned SQL and publish small immutable analytics snapshots."""
from __future__ import annotations

import csv
import hashlib
import json
import logging
import os
import time
from datetime import date, datetime, timezone
from decimal import Decimal
from pathlib import Path
from uuid import uuid4

from psycopg import IsolationLevel
from psycopg.rows import dict_row

ROOT = Path(__file__).resolve().parents[2]
SQL_DIR = ROOT / "sql" / "analytics"
QUERY_NAMES = (
    "categories", "coverage", "delivery", "financial_exceptions", "financial_summary",
    "kpi_summary", "monthly", "multiple_payments", "orders_by_status", "payments_by_type",
    "quality_checks", "quarterly", "seller_states", "sellers", "source_quality",
    "source_volumes", "top_categories", "top_products", "top_sellers", "yearly",
)
RAW_TABLES = (
    "orders", "customers", "products", "sellers", "order_items",
    "payments", "reviews", "category_translation", "geolocation",
)
MARTS_TABLES = (
    "dim_customers", "dim_products", "dim_sellers", "dim_date",
    "fact_orders", "fact_order_items", "fact_payments",
)
REQUIRED_RELATIONS = (
    tuple("raw." + t for t in RAW_TABLES)
    + tuple("staging.stg_" + t for t in RAW_TABLES)
    + tuple("marts." + t for t in MARTS_TABLES)
)


class AnalyticsError(RuntimeError):
    """A missing dependency or a failed technical check."""


def json_value(value):
    """Keep exact money as strings; never silently round it through float."""
    if isinstance(value, Decimal):
        return str(value)
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    raise TypeError("Unsupported export type: " + type(value).__name__)


def execute_query(connection, sql):
    with connection.cursor(row_factory=dict_row) as cursor:
        cursor.execute(sql)
        columns = [c.name for c in cursor.description]
        return {"columns": columns, "rows": list(cursor.fetchall())}


def collect(connection, *, sql_dir=SQL_DIR, timeout_ms=60000):
    """One repeatable, read-only snapshot. Caller owns and closes connection."""
    started = time.monotonic()
    durations = {}
    connection.isolation_level = IsolationLevel.REPEATABLE_READ
    connection.read_only = True
    with connection.transaction():
        with connection.cursor() as cursor:
            cursor.execute("SET LOCAL max_parallel_workers_per_gather = 0")
            cursor.execute("SET LOCAL jit = off")
            cursor.execute("SELECT set_config('statement_timeout', %s, true)",
                           (str(timeout_ms),))
            missing = []
            for relation in REQUIRED_RELATIONS:
                cursor.execute("SELECT to_regclass(%s)", (relation,))
                if cursor.fetchone()[0] is None:
                    missing.append(relation)
            if missing:
                raise AnalyticsError("Relations absentes : " + ", ".join(missing))
        files = sorted(sql_dir.glob("*.sql"))
        missing_sql = sorted(set(QUERY_NAMES) - {path.stem for path in files})
        if missing_sql:
            raise AnalyticsError("Requêtes Analytics absentes : " + ", ".join(missing_sql))
        results = {}
        for path in files:
            logging.getLogger(__name__).info("SQL %s", path.stem)
            query_started = time.monotonic()
            results[path.stem] = execute_query(connection, path.read_text(encoding="utf-8"))
            durations[path.stem] = round(time.monotonic() - query_started, 4)
        metadata = execute_query(connection, """SELECT current_database() AS database,
            current_setting('server_version') AS postgres_version,
            transaction_timestamp() AS snapshot_at,
            current_setting('transaction_read_only') AS read_only,
            current_setting('transaction_isolation') AS isolation""")["rows"][0]
    metadata["sql_sha256"] = {
        p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in files
    }
    metadata["duration_seconds"] = round(time.monotonic() - started, 4)
    metadata["query_durations_seconds"] = durations
    return results, metadata


def technical_checks(results):
    checks = list(results["quality_checks"]["rows"])
    for row in results.get("source_volumes", {}).get("rows", []):
        checks.append({"check_name": "snapshot_volume_" + row["dataset"],
                       "expected_rows": row["expected_rows"], "actual_rows": row["actual_rows"],
                       "failures": abs(row["actual_rows"] - row["expected_rows"])})
    return checks


def technical_failures(results):
    return [row for row in technical_checks(results) if row["failures"] != 0]


def publish(results, metadata, output_dir):
    """Publish immutable run; update latest only after all checks and writes pass."""
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    run_id = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S") + "_" + uuid4().hex[:12]
    run_dir = output_dir / "runs" / run_id
    run_dir.mkdir(parents=True, exist_ok=False)
    failures = technical_failures(results)
    report = {
        "status": "failed" if failures else "passed",
        "run_id": run_id,
        "metadata": metadata,
        "critical_failures": failures,
        "checks": technical_checks(results),
        "business_financial_observations": results["financial_summary"]["rows"],
        "financial_tolerance_brl": "0",
        "results": results,
    }
    (run_dir / "report.json").write_text(
        json.dumps(report, default=json_value, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    if not failures:
        for name, result in results.items():
            with (run_dir / (name + ".csv")).open("w", encoding="utf-8", newline="") as stream:
                writer = csv.DictWriter(stream, fieldnames=result["columns"])
                writer.writeheader()
                writer.writerows(result["rows"])
        manifest = {
            "status": "passed", "run_id": run_id,
            "report": str(Path("runs") / run_id / "report.json"),
            "files_sha256": {
                p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                for p in sorted(run_dir.iterdir())
            },
        }
        temp_pointer = output_dir / ("latest." + uuid4().hex + ".tmp")
        temp_pointer.write_text(json.dumps(manifest, indent=2), encoding="utf-8")
        os.replace(temp_pointer, output_dir / "latest.json")
    return report, run_dir
