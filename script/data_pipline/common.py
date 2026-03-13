from __future__ import annotations

import argparse
from pathlib import Path
from typing import List

from pyspark.sql import SparkSession


def get_spark() -> SparkSession:
    return SparkSession.getActiveSession() or SparkSession.builder.getOrCreate()


def parse_args(default_schema: str = "retails_demo") -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--schema", default=default_schema, help="Target schema name")
    return parser.parse_args()


def _sql_dir() -> Path:
    # script/data_pipline/common.py -> script/sql
    return Path(__file__).resolve().parents[1] / "sql"


def read_sql(sql_file_name: str) -> str:
    sql_path = _sql_dir() / sql_file_name
    return sql_path.read_text(encoding="utf-8")


def _split_statements(sql_text: str) -> List[str]:
    statements: List[str] = []
    buffer: List[str] = []
    for line in sql_text.splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("--"):
            continue
        buffer.append(line)
        if stripped.endswith(";"):
            statements.append("\n".join(buffer).strip().rstrip(";"))
            buffer = []
    if buffer:
        statements.append("\n".join(buffer).strip().rstrip(";"))
    return [s for s in statements if s]


def run_sql_file(spark: SparkSession, sql_file_name: str, schema: str) -> None:
    sql_text = read_sql(sql_file_name).replace("${schema}", schema)
    for stmt in _split_statements(sql_text):
        spark.sql(stmt)
