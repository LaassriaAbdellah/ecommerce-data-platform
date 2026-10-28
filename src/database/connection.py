
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

# Chemin vers la racine du projet
PROJECT_ROOT = Path(__file__).resolve().parents[2]

# Charger les variables du fichier .env
load_dotenv(PROJECT_ROOT / ".env")


def get_connection():
    """Créer une connexion à PostgreSQL."""

    return psycopg.connect(
        host=os.environ["SHOPFLOW_DB_HOST"],
        port=int(os.environ["SHOPFLOW_DB_PORT"]),
        dbname=os.environ["SHOPFLOW_DB_NAME"],
        user=os.environ["SHOPFLOW_DB_USER"],
        password=os.environ["SHOPFLOW_DB_PASSWORD"],
    )
