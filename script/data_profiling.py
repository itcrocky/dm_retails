import pandas as pd
import numpy as np
import os
from collections import Counter

def profile_column(col):
    stats = {}
    stats['dtype'] = col.dtype.name
    stats['num_null'] = int(col.isnull().sum())
    stats['pct_null'] = round(100 * col.isnull().mean(), 2)
    stats['num_unique'] = int(col.nunique(dropna=True))
    stats['top_20'] = col.value_counts(dropna=False).head(20).to_dict()
    if np.issubdtype(col.dtype, np.number):
        stats['min'] = col.min()
        stats['max'] = col.max()
        stats['mean'] = col.mean()
        stats['std'] = col.std()
        stats['outliers'] = col[(np.abs(col - col.mean()) > 3 * col.std())].tolist()[:10]
    if col.name.lower() in ['order_date', 'timestamp', 'date', 'order_timestamp']:
        try:
            dt_col = pd.to_datetime(col, errors='coerce')
            stats['min_timestamp'] = str(dt_col.min())
            stats['max_timestamp'] = str(dt_col.max())
        except Exception:
            stats['min_timestamp'] = stats['max_timestamp'] = None
    return stats

def profile_file(filepath, unique_id=None):
    df = pd.read_csv(filepath)
    profile = {'columns': {}, 'unique_id_check': None, 'high_null_columns': []}
    for col in df.columns:
        col_stats = profile_column(df[col])
        profile['columns'][col] = col_stats
        if col_stats['pct_null'] > 20:
            profile['high_null_columns'].append(col)
    if unique_id and unique_id in df.columns:
        profile['unique_id_check'] = df[unique_id].is_unique
    return profile, df

def check_join_integrity(df1, key1, df2, key2):
    missing = set(df1[key1]) - set(df2[key2])
    return len(missing), list(missing)[:10]

def dataset_description(name):
    desc = {
        'customer.csv': 'Contains customer demographic and contact information for retail customers.',
        'product.csv': 'Contains product catalog information including category, supplier, and pricing.',
        'order_header.csv': 'Contains order-level information including customer, timestamp, channel, and region.',
        'order_line.csv': 'Contains line-level details for each order, including product, quantity, and price.'
    }
    return desc.get(name, '')

def main():
    base = os.path.dirname(__file__)
    data_dir = os.path.join(base, '../data')
    out_dir = os.path.join(base, '../data_profiliing')
    os.makedirs(out_dir, exist_ok=True)
    summary = []
    details = []
    all_datasets = ['customer.csv', 'product.csv', 'order_header.csv', 'order_line.csv']
    summary.append('# Data Profiling Summary\n')
    summary.append('This profiling covers four datasets generated for a retail organization. Each dataset is described below.\n')
    for fname in all_datasets:
        desc = dataset_description(fname)
        profile, df = profile_file(os.path.join(data_dir, fname), unique_id='product_id' if fname=='product.csv' else ('order_id' if fname=='order_header.csv' else None))
        summary.append(f"## {fname}\n{desc}\nRows: {df.shape[0]}, Columns: {df.shape[1]}\n")
        details.append(f"# {fname}\n{desc}\n- Total rows: {df.shape[0]}\n- Total columns: {df.shape[1]}\n- Unique identifier: {'product_id' if fname=='product.csv' else ('order_id' if fname=='order_header.csv' else 'N/A')}\n- High null % columns: {profile['high_null_columns']}\n")
        for col, stats in profile['columns'].items():
            details.append(f"## Column: {col}\n- dtype: {stats['dtype']}\n- num_null: {stats['num_null']}\n- pct_null: {stats['pct_null']}\n- num_unique: {stats['num_unique']}\n- top 20 values: {stats['top_20']}\n")
            if 'min' in stats and 'max' in stats:
                details.append(f"- min: {stats['min']}\n- max: {stats['max']}\n")
            if 'min_timestamp' in stats and 'max_timestamp' in stats:
                details.append(f"- min_timestamp: {stats['min_timestamp']}\n- max_timestamp: {stats['max_timestamp']}\n")
    # Data integrity checks
    # Unique IDs
    prod_profile, prod_df = profile_file(os.path.join(data_dir, 'product.csv'), unique_id='product_id')
    oh_profile, oh_df = profile_file(os.path.join(data_dir, 'order_header.csv'), unique_id='order_id')
    cust_profile, cust_df = profile_file(os.path.join(data_dir, 'customer.csv'))
    ol_profile, ol_df = profile_file(os.path.join(data_dir, 'order_line.csv'))
    details.append(f"\n# Data Integrity Checks\n")
    details.append(f"product.csv unique_id_integrity: {prod_profile['unique_id_check']}\n")
    details.append(f"order_header.csv unique_id_integrity: {oh_profile['unique_id_check']}\n")
    oh_missing_cust, oh_missing_cust_list = check_join_integrity(oh_df, 'customer_id', cust_df.reset_index().rename(columns={'index':'customer_id'}), 'customer_id')
    ol_missing_order, ol_missing_order_list = check_join_integrity(ol_df, 'order_id', oh_df, 'order_id')
    ol_missing_prod, ol_missing_prod_list = check_join_integrity(ol_df, 'product_id', prod_df, 'product_id')
    details.append(f"order_header.customer_id -> customer.csv missing: {oh_missing_cust}, examples: {oh_missing_cust_list}\n")
    details.append(f"order_line.order_id -> order_header.csv missing: {ol_missing_order}, examples: {ol_missing_order_list}\n")
    details.append(f"order_line.product_id -> product.csv missing: {ol_missing_prod}, examples: {ol_missing_prod_list}\n")
    # Write details
    with open(os.path.join(out_dir, 'data_profiling_details.md'), 'w') as f:
        for d in details:
            f.write(str(d) + '\n')
    # Write summary
    with open(os.path.join(out_dir, 'data_profling_summary.md'), 'w') as f:
        for s in summary:
            f.write(str(s) + '\n')
        f.write(f"\nTotal datasets: 4\n")

if __name__ == '__main__':
    main()
