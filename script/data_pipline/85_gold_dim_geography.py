from common import get_spark, parse_args, run_sql_file


def main() -> None:
    args = parse_args()
    spark = get_spark()
    run_sql_file(spark, "silver_to_gold_gold_dim_geography.sql", args.schema)
    print(f"[DONE] Loaded {args.schema}.gold_dim_geography")


if __name__ == "__main__":
    main()
