
import io

import pandas as pd
from psycopg import sql

from src.database.connection import get_connection
from src.ingestion.config import DatasetConfig


BATCH_SIZE = 5000


def prepare_batch(batch, config):
    prepared = batch[list(config.columns)].copy()

    integer_columns = {
        "customers": ["customer_zip_code_prefix"],
        "products": [
            "product_name_lenght",
            "product_description_lenght",
            "product_photos_qty",
        ],
        "sellers": ["seller_zip_code_prefix"],
        "order_items": ["order_item_id"],
        "payments": [
            "payment_sequential",
            "payment_installments",
        ],
        "reviews": ["review_score"],
        "geolocation": ["geolocation_zip_code_prefix"],
    }

    decimal_columns = {
        "products": [
            "product_weight_g",
            "product_length_cm",
            "product_height_cm",
            "product_width_cm",
        ],
        "order_items": ["price", "freight_value"],
        "payments": ["payment_value"],
        "geolocation": [
            "geolocation_lat",
            "geolocation_lng",
        ],
    }

    for col in integer_columns.get(config.name, []):
        values = pd.to_numeric(prepared[col], errors="raise")

        # Refuser les valeurs réellement décimales
        invalid = values.notna() & (values % 1 != 0)

        if invalid.any():
            raise ValueError(
                f"{config.name}.{col} contient "
                "des valeurs non entières"
            )

        prepared[col] = values.astype("Int64")

    for col in decimal_columns.get(config.name, []):
        prepared[col] = pd.to_numeric(
            prepared[col],
            errors="raise",
        )

    return prepared



def load_dataset(config: DatasetConfig):
    if not config.csv_path.is_file():
        raise FileNotFoundError(config.csv_path)

    if not config.columns:
        raise ValueError("Aucune colonne configurée")

    if not set(config.conflict_columns).issubset(config.columns):
        raise ValueError("Clés de conflit absentes des colonnes")

    total_read = 0
    total_inserted = 0

    table = sql.Identifier(*config.table_name.split("."))
    columns = sql.SQL(", ").join(
        sql.Identifier(c) for c in config.columns
    )

    with get_connection() as conn:
        with conn.cursor() as cur:

            if not config.conflict_columns:
                # Rechargement complet pour geolocation
                cur.execute(
                    sql.SQL("DELETE FROM {}").format(table)
                )

            else:
                cur.execute(
                    sql.SQL(
                        "CREATE TEMP TABLE staging_data "
                        "(LIKE {} INCLUDING DEFAULTS) ON COMMIT DROP"
                    ).format(table)
                )

            for batch_number, batch in enumerate(
                pd.read_csv(
                    config.csv_path,
                    chunksize=BATCH_SIZE,
                    dtype="string",
                ),
                start=1,
            ):
                missing = set(config.columns) - set(batch.columns)

                if missing:
                    raise ValueError(
                        f"Colonnes manquantes : {missing}"
                    )

                prepared = prepare_batch(batch, config)

                buffer = io.StringIO()
                prepared.to_csv(
                    buffer,
                    index=False,
                    header=False,
                    na_rep="",
                )
                buffer.seek(0)

                if config.conflict_columns:
                    cur.execute("TRUNCATE staging_data")

                    copy_query = sql.SQL(
                        "COPY staging_data ({}) "
                        "FROM STDIN WITH (FORMAT CSV)"
                    ).format(columns)
                else:
                    copy_query = sql.SQL(
                        "COPY {} ({}) "
                        "FROM STDIN WITH (FORMAT CSV)"
                    ).format(table, columns)

                with cur.copy(copy_query) as copy:
                    while data := buffer.read(65536):
                        copy.write(data)

                if config.conflict_columns:
                    conflicts = sql.SQL(", ").join(
                        sql.Identifier(c)
                        for c in config.conflict_columns
                    )

                    insert_query = sql.SQL(
                        "INSERT INTO {} ({}) "
                        "SELECT {} FROM staging_data "
                        "ON CONFLICT ({}) DO NOTHING"
                    ).format(
                        table, columns, columns, conflicts
                    )

                    cur.execute(insert_query)
                    inserted = cur.rowcount
                else:
                    inserted = len(batch)

                total_read += len(batch)
                total_inserted += inserted

                print(
                    f"Lot {batch_number} : "
                    f"{len(batch)} lues, "
                    f"{inserted} insérées"
                )

    print(f"\nDataset : {config.name}")
    print(f"Lignes lues : {total_read}")
    print(f"Lignes insérées : {total_inserted}")
    print(
        f"Lignes ignorées : "
        f"{total_read - total_inserted}"
    )

    return total_read, total_inserted

