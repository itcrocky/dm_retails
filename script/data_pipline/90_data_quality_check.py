from common import get_spark, parse_args, run_sql_file


def main() -> None:
    args = parse_args()
    spark = get_spark()
    run_sql_file(spark, "bronze_to_silver_data_quality.sql", args.schema)
    print(f"[DONE] Data quality checks stored in {args.schema}.silver_dq_results")


if __name__ == "__main__":
    main()
