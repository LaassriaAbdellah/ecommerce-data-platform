"""PowerShell: .\\.venv\\Scripts\\python.exe -m src.analytics.run_analytics"""
from __future__ import annotations

import argparse
import logging
import os
from pathlib import Path

import psycopg

from src.analytics.engine import ROOT, AnalyticsError, collect, publish
from src.database.connection import get_connection

LOGGER = logging.getLogger(__name__)


def main(argv=None):
    parser = argparse.ArgumentParser(description="ShopFlow batch analytics (lecture seule)")
    parser.add_argument("--output-dir", type=Path, default=ROOT / "data" / "analytics")
    parser.add_argument("--statement-timeout-ms", type=int, default=60000)
    args = parser.parse_args(argv)
    if args.statement_timeout_ms <= 0:
        parser.error("--statement-timeout-ms doit être positif")
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
    os.environ.setdefault("PGCONNECT_TIMEOUT", "5")
    try:
        with get_connection() as connection:
            results, metadata = collect(connection, timeout_ms=args.statement_timeout_ms)
        report, run_dir = publish(results, metadata, args.output_dir)
        if report["critical_failures"]:
            LOGGER.error("%s contrôles techniques en échec ; rapport : %s",
                         len(report["critical_failures"]), run_dir / "report.json")
            return 1
        kpi = results["kpi_summary"]["rows"][0]
        LOGGER.info("Analytics terminées : %s commandes, valeur %s BRL, panier %s BRL",
                    kpi["total_orders"], kpi["gross_order_value_brl"], kpi["average_basket_brl"])
        LOGGER.info("%s contrôles techniques réussis ; exports : %s",
                    len(report["checks"]), run_dir)
        return 0
    except AnalyticsError as error:
        LOGGER.error("%s", error)
        return 1
    except (psycopg.Error, KeyError, ValueError, OSError) as error:
        # Do not print connection parameters or potentially sensitive driver messages.
        LOGGER.error("Exécution interrompue (%s, SQLSTATE=%s). Vérifier .env, objets SQL et permissions.",
                     type(error).__name__, getattr(error, "sqlstate", None))
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
