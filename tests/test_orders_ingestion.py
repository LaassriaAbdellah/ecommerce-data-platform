from src.database.connection import get_connection
from src.ingestion.orders_loader import load_orders


def test_orders_ingestion_idempotence():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM raw.orders")
            count_before = cur.fetchone()[0]

    assert count_before == 99441

    load_orders()

    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM raw.orders")
            count_after = cur.fetchone()[0]

    assert count_after == count_before