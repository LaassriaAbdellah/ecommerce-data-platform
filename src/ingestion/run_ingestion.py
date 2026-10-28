
from src.ingestion.config import (
    CUSTOMERS_CONFIG,
    ORDERS_CONFIG,
    PRODUCTS_CONFIG,
    SELLERS_CONFIG,
    ORDER_ITEMS_CONFIG,
    PAYMENTS_CONFIG,
    REVIEWS_CONFIG,
    CATEGORY_TRANSLATION_CONFIG,
    GEOLOCATION_CONFIG,
)

from src.ingestion.generic_loader import load_dataset


DATASETS = [
    CUSTOMERS_CONFIG,
    ORDERS_CONFIG,
    PRODUCTS_CONFIG,
    SELLERS_CONFIG,
    ORDER_ITEMS_CONFIG,
    PAYMENTS_CONFIG,
    REVIEWS_CONFIG,
    CATEGORY_TRANSLATION_CONFIG,
    GEOLOCATION_CONFIG,
]



def run_pipeline():
    print("=== Démarrage du pipeline ShopFlow ===")

    succeeded = []
    failed = []

    for config in DATASETS:
        print(f"\nChargement : {config.name}")

        try:
            load_dataset(config)
            succeeded.append(config.name)

        except Exception as e:
            print(f"ERREUR dans {config.name} : {e}")
            failed.append(config.name)

    print("\n=== Résumé du pipeline ===")
    print(f"Datasets réussis : {succeeded}")
    print(f"Datasets échoués : {failed}")


if __name__ == "__main__":
    run_pipeline()
