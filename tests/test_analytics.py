"""Unit tests: no PostgreSQL connection and no development data writes."""
import json
from datetime import date
from decimal import Decimal
from unittest.mock import MagicMock

import pytest

from src.analytics.engine import (
    AnalyticsError, collect, json_value, publish, technical_failures,
)
from src.analytics import run_analytics


def sample_results(failures=0):
    return {
        "quality_checks": {"columns": ["check_name", "failures"], "rows": [
            {"check_name": "volumes", "failures": failures}]},
        "financial_summary": {"columns": ["difference_brl"], "rows": [
            {"difference_brl": Decimal("-5.00")}]},
        "kpi_summary": {"columns": ["total_orders", "gross_order_value_brl", "average_basket_brl"],
                        "rows": [{"total_orders": 5, "gross_order_value_brl": Decimal("280.00"),
                                  "average_basket_brl": None}]},
    }


def test_export_keeps_decimal_and_null(tmp_path):
    report, path = publish(sample_results(), {"date": date(2020, 1, 1)}, tmp_path)
    saved = json.loads((path / "report.json").read_text(encoding="utf-8"))
    assert saved["results"]["kpi_summary"]["rows"][0]["gross_order_value_brl"] == "280.00"
    assert saved["results"]["kpi_summary"]["rows"][0]["average_basket_brl"] is None
    assert saved["metadata"]["date"] == "2020-01-01"
    assert report["status"] == "passed"
    assert (path / "kpi_summary.csv").read_text().splitlines()[1] == "5,280.00,"


def test_rerun_keeps_previous_success_and_same_results(tmp_path):
    _, first = publish(sample_results(), {}, tmp_path)
    _, second = publish(sample_results(), {}, tmp_path)
    assert first != second
    assert (first / "kpi_summary.csv").read_bytes() == (second / "kpi_summary.csv").read_bytes()
    pointer = json.loads((tmp_path / "latest.json").read_text())
    assert pointer["run_id"] == second.name
    assert (first / "report.json").exists()


def test_critical_failure_does_not_publish_success(tmp_path):
    publish(sample_results(), {}, tmp_path)
    previous = (tmp_path / "latest.json").read_bytes()
    report, failed = publish(sample_results(1), {}, tmp_path)
    assert report["status"] == "failed"
    assert len(technical_failures(sample_results(1))) == 1
    assert not (failed / "kpi_summary.csv").exists()
    assert (tmp_path / "latest.json").read_bytes() == previous


def test_business_difference_is_not_technical_failure():
    assert technical_failures(sample_results()) == []


def test_expected_snapshot_volume_detects_upstream_loss():
    results = sample_results()
    results["source_volumes"] = {"rows": [
        {"dataset": "orders", "actual_rows": 4, "expected_rows": 5}]}
    assert technical_failures(results)[0]["failures"] == 1


def test_unsupported_json_type():
    with pytest.raises(TypeError):
        json_value(object())


def test_missing_relations_fail_before_queries():
    connection = MagicMock()
    connection.cursor.return_value.__enter__.return_value.fetchone.return_value = (None,)
    with pytest.raises(AnalyticsError, match="Relations absentes"):
        collect(connection)
    assert connection.read_only is True


def test_missing_sql_file_blocks_publication(tmp_path):
    connection = MagicMock()
    connection.cursor.return_value.__enter__.return_value.fetchone.return_value = ("present",)
    with pytest.raises(AnalyticsError, match="Requêtes Analytics absentes"):
        collect(connection, sql_dir=tmp_path)


@pytest.mark.parametrize("failure,expected", [(0, 0), (1, 1)])
def test_cli_exit_code(monkeypatch, tmp_path, failure, expected):
    monkeypatch.setattr(run_analytics, "get_connection", MagicMock())
    monkeypatch.setattr(run_analytics, "collect", lambda *a, **kw: (sample_results(failure), {}))
    assert run_analytics.main(["--output-dir", str(tmp_path)]) == expected


def test_cli_config_error_is_nonzero(monkeypatch, tmp_path):
    def missing():
        raise KeyError("SHOPFLOW_DB_HOST")
    monkeypatch.setattr(run_analytics, "get_connection", missing)
    assert run_analytics.main(["--output-dir", str(tmp_path)]) == 2
    assert not (tmp_path / "latest.json").exists()
