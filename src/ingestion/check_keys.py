
from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data" / "processed"

KEYS = {
    "orders": ["order_id"],
    "customers": ["customer_id"],
    "products": ["product_id"],
    "sellers": ["seller_id"],
    "order_items": ["order_id", "order_item_id"],
    "payments": ["order_id", "payment_sequential"],
    "reviews": ["review_id"],
    "category_translation": ["product_category_name"],
    "geolocation": ["geolocation_zip_code_prefix"],
}


def check_keys():
    for dataset, key_columns in KEYS.items():
        path = DATA_DIR / f"{dataset}_validated.csv"

        if not path.exists():
            print(f"{dataset}: fichier introuvable")
            continue

        df = pd.read_csv(path, dtype="string")

        duplicates = df.duplicated(
            subset=key_columns,
            keep=False
        ).sum()

        missing = df[key_columns].isna().any(axis=1).sum()

        print(f"\nDataset : {dataset}")
        print(f"Total lignes : {len(df)}")
        print(f"Colonnes de clé : {key_columns}")
        print(f"Lignes avec clé dupliquée : {duplicates}")
        print(f"Lignes avec clé manquante : {missing}")


if __name__ == "__main__":
    check_keys()
