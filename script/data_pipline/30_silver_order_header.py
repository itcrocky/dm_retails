from common import get_spark, parse_args, run_sql_file


def main() -> None:
    args = parse_args()
    spark = get_spark()
    run_sql_file(spark, "bronze_to_silver_cleaning.sql", args.schema)
    run_sql_file(spark, "bronze_to_silver_silver_order_header.sql", args.schema)
    print(f"[DONE] Loaded {args.schema}.silver_order_header")


if __name__ == "__main__":
    main()
