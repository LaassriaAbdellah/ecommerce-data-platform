
from pathlib import Path
import csv
import io

import pandas as pd

from src.database.connection import get_connection


PROJECT_ROOT = Path(__file__).resolve().parents[2]

CSV_PATH = (
    PROJECT_ROOT
    / "data"
    / "processed"
    / "orders_validated.csv"
)

BATCH_SIZE = 1000

ORDER_COLUMNS = [
    "order_id",
    "customer_id",
    "order_status",
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
    "quality_issue_count",
    "quality_status",
    "quality_issues",
]


def read_orders_batches():
    """Lire les commandes par lots."""

    for batch in pd.read_csv(
        CSV_PATH,
        chunksize=BATCH_SIZE,
        dtype={
            "order_id": "string",
            "customer_id": "string",
        },
    ):
        yield batch


def load_orders():
    """Charger les commandes sans créer de doublons."""

    total_read = 0
    total_inserted = 0

    columns_sql = ", ".join(ORDER_COLUMNS)

    with get_connection() as conn:
        with conn.cursor() as cur:

            # 1. Créer une table temporaire vide
            cur.execute("""
                CREATE TEMP TABLE staging_orders
                (LIKE raw.orders INCLUDING DEFAULTS)
                ON COMMIT DROP
            """)

            # 2. Lire les données par lots
            for batch_number, batch in enumerate(
                read_orders_batches(),
                start=1,
            ):

                missing = set(ORDER_COLUMNS) - set(batch.columns)

                if missing:
                    raise ValueError(
                        f"Colonnes manquantes : {missing}"
                    )

                prepared = batch[ORDER_COLUMNS].astype(object)
                prepared = prepared.where(
                    pd.notna(prepared), None
                )

                # 3. Créer un CSV en mémoire
                buffer = io.StringIO()

                prepared.to_csv(
                    buffer,
                    index=False,
                    header=False,
                    quoting=csv.QUOTE_MINIMAL,
                    na_rep="",
                )

                buffer.seek(0)

                # 4. Vider le staging avant chaque lot
                cur.execute("TRUNCATE staging_orders")

                # 5. Charger le lot avec COPY
                with cur.copy(
                    f"""
                    COPY staging_orders ({columns_sql})
                    FROM STDIN WITH (FORMAT CSV)
                    """
                ) as copy:

                    while data := buffer.read(65536):
                        copy.write(data)

                # 6. Insérer uniquement les nouvelles commandes
                cur.execute(
                    f"""
                    INSERT INTO raw.orders ({columns_sql})
                    SELECT {columns_sql}
                    FROM staging_orders
                    ON CONFLICT (order_id) DO NOTHING
                    """
                )

                inserted = cur.rowcount

                total_read += len(batch)
                total_inserted += inserted

                print(
                    f"Lot {batch_number} : "
                    f"{len(batch)} lues, "
                    f"{inserted} insérées"
                )

    print("\n--- Résultat du pipeline ---")
    print(f"Lignes lues : {total_read}")
    print(f"Nouvelles lignes : {total_inserted}")
    print(f"Lignes ignorées : {total_read - total_inserted}")


if __name__ == "__main__":
    load_orders()
