
from src.database.connection import get_connection


def test_database_connection():
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT current_database(), current_user")
            result = cur.fetchone()

    assert result == ("shopflow_db", "shopflow")
