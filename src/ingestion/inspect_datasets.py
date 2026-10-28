
from pathlib import Path
import pandas as pd

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data" / "processed"


def inspect_datasets():
    for csv_path in sorted(DATA_DIR.glob("*.csv")):
        df = pd.read_csv(csv_path, nrows=5)

        print(f"\n{'=' * 50}")
        print(f"Dataset : {csv_path.name}")
        print(f"Colonnes ({len(df.columns)}) :")

        for column in df.columns:
            print(f"  - {column}")


if __name__ == "__main__":
    inspect_datasets()
