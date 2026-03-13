# customer.csv
Contains customer demographic and contact information for retail customers.
- Total rows: 1000
- Total columns: 8
- Unique identifier: N/A
- High null % columns: []

## Column: name
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 356
- top 20 values: {'Michael': 23, 'Christopher': 19, 'David': 17, 'James': 15, 'John': 15, 'Daniel': 14, 'Jessica': 13, 'Joseph': 12, 'William': 12, 'Timothy': 11, 'Sarah': 11, 'Elizabeth': 11, 'Jennifer': 11, 'Lauren': 10, 'Matthew': 10, 'Thomas': 9, 'Lisa': 9, 'Ashley': 9, 'Andrew': 9, 'Justin': 8}

## Column: surname
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 488
- top 20 values: {'Smith': 20, 'Williams': 16, 'Johnson': 15, 'Garcia': 12, 'Jackson': 10, 'Martinez': 8, 'Taylor': 8, 'Lee': 7, 'Howard': 7, 'Gonzalez': 7, 'Brown': 7, 'Jones': 7, 'Thompson': 7, 'Rodriguez': 7, 'Davis': 6, 'Adams': 6, 'Wright': 6, 'Hernandez': 6, 'Cunningham': 6, 'Murray': 6}

## Column: phone
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 1000
- top 20 values: {'424-558-9360': 1, '468-492-5969': 1, '895-778-2460': 1, '764.381.3526': 1, '343.415.8179x9562': 1, '451.500.0049x93714': 1, '(301)813-0543x080': 1, '+1-548-338-9854x1648': 1, '(375)332-6013x06486': 1, '404.538.8052x6795': 1, '688.841.7413x439': 1, '3514192504': 1, '+1-977-232-6921x124': 1, '+1-401-566-4707x07974': 1, '8983247480': 1, '+1-675-984-0195x1683': 1, '601.660.4612': 1, '4282076040': 1, '523-213-8588x49648': 1, '(938)771-4633': 1}

## Column: email
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 997
- top 20 values: {'jessica89@example.com': 2, 'cruzjennifer@example.com': 2, 'christopher98@example.com': 2, 'olsonpatrick@example.net': 1, 'zachary65@example.org': 1, 'lopezmichelle@example.org': 1, 'villanuevaashley@example.com': 1, 'sanfordjohn@example.org': 1, 'kaylaholland@example.net': 1, 'wgibson@example.org': 1, 'prestonstephen@example.net': 1, 'garciaeric@example.org': 1, 'mercedes64@example.net': 1, 'sarasavage@example.com': 1, 'scottsamantha@example.net': 1, 'ijohnson@example.com': 1, 'mmills@example.com': 1, 'theresa61@example.com': 1, 'garciawilliam@example.com': 1, 'celliott@example.org': 1}

## Column: address
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 1000
- top 20 values: {'Unit 1981 Box 7530, DPO AP 74916': 1, '9037 Carter Loaf Suite 507, Wadechester, TN 52518': 1, '25569 Alicia Manors, West Brenda, MD 92120': 1, '031 Michael Port Suite 447, Lawsonland, KY 27510': 1, 'USNS Conway, FPO AE 10247': 1, '8489 Alyssa Canyon Apt. 726, North Emily, WA 20703': 1, 'Unit 8149 Box 2663, DPO AA 45132': 1, '75195 Brian Groves Suite 711, Royville, WY 74419': 1, '4481 Rachel Roads, West Staceyland, MD 71911': 1, 'USCGC Snyder, FPO AA 74947': 1, '8926 Paige Avenue Apt. 974, Johnsonshire, MT 92846': 1, '25335 Melinda Causeway, West Crystal, OK 80535': 1, '1348 Wilson Causeway, South Bryan, PR 84172': 1, '6063 Jill Isle Suite 629, West Nicole, ID 42377': 1, 'PSC 3146, Box 3035, APO AA 40132': 1, '4176 Krueger Shores Suite 697, New Johnburgh, MI 84164': 1, '175 Gerald Ville Suite 137, West Brittany, MO 30310': 1, '61116 Jonathan Underpass Apt. 524, Fishershire, TN 02111': 1, 'PSC 5745, Box 5267, APO AE 64689': 1, 'Unit 5005 Box 4948, DPO AP 26566': 1}

## Column: country
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 244
- top 20 values: {'U.S.': 14, 'Congo': 12, 'Tajikistan': 10, 'USA': 10, 'US': 10, 'Falkland Islands (Malvinas)': 10, 'Iceland': 9, 'Puerto Rico': 9, 'Malaysia': 9, 'Montenegro': 8, 'Vietnam': 8, 'Isle of Man': 8, 'Korea': 8, 'Serbia': 8, 'Brunei Darussalam': 8, 'Madagascar': 8, 'Georgia': 7, 'Croatia': 7, 'Panama': 7, 'Kenya': 7}

## Column: age
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 63
- top 20 values: {59: 27, 63: 23, 26: 22, 25: 22, 66: 22, 56: 21, 18: 21, 20: 21, 60: 21, 21: 21, 37: 21, 51: 19, 41: 19, 45: 19, 44: 18, 80: 18, 28: 18, 65: 18, 75: 17, 73: 17}

- min: 18
- max: 80

## Column: gender
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 3
- top 20 values: {'Female': 341, 'Other': 331, 'Male': 328}

# product.csv
Contains product catalog information including category, supplier, and pricing.
- Total rows: 300
- Total columns: 6
- Unique identifier: product_id
- High null % columns: []

## Column: product_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 300
- top 20 values: {1: 1, 207: 1, 205: 1, 204: 1, 203: 1, 202: 1, 201: 1, 200: 1, 199: 1, 198: 1, 197: 1, 196: 1, 195: 1, 194: 1, 193: 1, 192: 1, 191: 1, 206: 1, 208: 1, 189: 1}

- min: 1
- max: 300

## Column: product_name
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 295
- top 20 values: {'Social Pro': 2, 'Financial Pro': 2, 'Off Pro': 2, 'Price Air': 2, 'Maintain Air': 2, 'Include Max': 1, 'Guy X': 1, 'Radio Pro': 1, 'Fight X': 1, 'Enjoy Elite': 1, 'Defense Pro': 1, 'Sport Go': 1, 'Read Max': 1, 'Study Go': 1, 'Build Air': 1, 'Happy Pro': 1, 'Near Elite': 1, 'Watch Air': 1, 'Peace Elite': 1, 'World Pro': 1}

## Column: product_category
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 6
- top 20 values: {'Headphones': 65, 'Smartphones': 53, 'Laptops': 52, 'Wearables': 48, 'Accessories': 41, 'Cameras': 41}

## Column: product_supplier
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 10
- top 20 values: {'Canon': 40, 'HP': 38, 'Dell': 34, 'Google': 32, 'Samsung': 31, 'Sony': 31, 'Apple': 30, 'Bose': 27, 'Nikon': 21, 'Microsoft': 16}

## Column: selling_price
- dtype: float64
- num_null: 8
- pct_null: 2.67
- num_unique: 292
- top 20 values: {nan: 8, 3149.56: 1, 2362.86: 1, 639.66: 1, 1759.25: 1, 232.53: 1, 1468.12: 1, 622.85: 1, 1348.6: 1, 1592.76: 1, 1722.64: 1, 3146.78: 1, 554.98: 1, 2080.71: 1, 279.2: 1, 1392.96: 1, 644.99: 1, 1395.17: 1, 1156.26: 1, 2789.12: 1}

- min: 65.21
- max: 3846.59

## Column: list_price
- dtype: float64
- num_null: 0
- pct_null: 0.0
- num_unique: 300
- top 20 values: {3286.74: 1, 657.96: 1, 265.58: 1, 1974.0: 1, 761.6: 1, 1783.7: 1, 2216.44: 1, 2768.66: 1, 1865.59: 1, 695.11: 1, 2534.92: 1, 384.18: 1, 1963.96: 1, 797.61: 1, 1969.67: 1, 3335.35: 1, 2646.58: 1, 1764.16: 1, 1583.33: 1, 310.33: 1}

- min: 67.46
- max: 3995.81

# order_header.csv
Contains order-level information including customer, timestamp, channel, and region.
- Total rows: 10000
- Total columns: 5
- Unique identifier: order_id
- High null % columns: []

## Column: order_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 10000
- top 20 values: {1: 1, 6671: 1, 6664: 1, 6665: 1, 6666: 1, 6667: 1, 6668: 1, 6669: 1, 6670: 1, 6672: 1, 6662: 1, 6673: 1, 6674: 1, 6675: 1, 6676: 1, 6677: 1, 6678: 1, 6679: 1, 6663: 1, 6661: 1}

- min: 1
- max: 10000

## Column: customer_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 1000
- top 20 values: {249: 24, 110: 22, 602: 21, 949: 19, 853: 19, 736: 19, 593: 18, 882: 17, 454: 17, 939: 17, 516: 17, 271: 17, 176: 17, 783: 17, 235: 17, 336: 17, 756: 17, 574: 17, 667: 17, 828: 17}

- min: 1
- max: 1000

## Column: order_date
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 10000
- top 20 values: {'2024-12-19 14:32:54': 1, '2023-12-25 23:31:30': 1, '2025-06-21 20:24:49': 1, '2024-12-19 04:20:47': 1, '2025-03-18 13:12:15': 1, '2023-04-21 19:53:09': 1, '2023-08-22 21:22:56': 1, '2024-01-20 22:54:06': 1, '2025-01-16 01:37:13': 1, '2024-01-17 03:44:10': 1, '2024-12-07 20:11:22': 1, '2023-05-17 02:36:37': 1, '2023-11-14 20:15:51': 1, '2023-11-24 05:51:10': 1, '2023-05-22 16:27:41': 1, '2025-08-12 18:07:29': 1, '2024-07-17 16:50:49': 1, '2023-10-22 21:32:58': 1, '2026-02-26 06:45:42': 1, '2024-11-07 23:38:27': 1}

- min_timestamp: 2023-03-07 09:33:03
- max_timestamp: 2026-03-07 05:38:12

## Column: selling_channel
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 2
- top 20 values: {'Online': 5031, 'In-Store': 4969}

## Column: region
- dtype: object
- num_null: 0
- pct_null: 0.0
- num_unique: 6
- top 20 values: {'South America': 1704, 'Africa': 1692, 'Europe': 1664, 'North America': 1652, 'Oceania': 1648, 'Asia': 1640}

# order_line.csv
Contains line-level details for each order, including product, quantity, and price.
- Total rows: 30210
- Total columns: 5
- Unique identifier: N/A
- High null % columns: []

## Column: order_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 10000
- top 20 values: {10000: 5, 6406: 5, 6408: 5, 8244: 5, 1775: 5, 1776: 5, 8242: 5, 1779: 5, 3707: 5, 6419: 5, 3705: 5, 1784: 5, 6421: 5, 8239: 5, 1788: 5, 6427: 5, 8232: 5, 1771: 5, 8253: 5, 1797: 5}

- min: 1
- max: 10000

## Column: order_line_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 30210
- top 20 values: {1: 1, 20136: 1, 20148: 1, 20147: 1, 20146: 1, 20145: 1, 20144: 1, 20143: 1, 20142: 1, 20141: 1, 20140: 1, 20139: 1, 20138: 1, 20137: 1, 20135: 1, 20150: 1, 20134: 1, 20133: 1, 20132: 1, 20131: 1}

- min: 1
- max: 30210

## Column: product_id
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 300
- top 20 values: {144: 134, 278: 133, 287: 130, 275: 125, 147: 124, 267: 121, 77: 121, 10: 120, 297: 120, 218: 118, 109: 118, 189: 118, 5: 118, 280: 117, 174: 117, 294: 117, 130: 117, 103: 117, 210: 116, 247: 116}

- min: 1
- max: 300

## Column: quantity
- dtype: int64
- num_null: 0
- pct_null: 0.0
- num_unique: 10
- top 20 values: {4: 3087, 2: 3075, 1: 3045, 10: 3041, 9: 3021, 3: 3002, 5: 3000, 6: 2999, 8: 2977, 7: 2963}

- min: 1
- max: 10

## Column: selling_price
- dtype: float64
- num_null: 0
- pct_null: 0.0
- num_unique: 29104
- top 20 values: {1990.92: 3, 1071.24: 3, 2531.01: 3, 3521.08: 3, 3575.95: 3, 3353.11: 3, 3193.33: 3, 835.34: 3, 260.42: 3, 343.43: 3, 3257.27: 3, 1797.67: 3, 3257.92: 3, 2325.81: 3, 2998.44: 3, 2398.33: 3, 3484.05: 3, 158.53: 3, 3976.65: 3, 2725.59: 3}

- min: 10.36
- max: 3999.89


# Data Integrity Checks

product.csv unique_id_integrity: True

order_header.csv unique_id_integrity: True

order_header.customer_id -> customer.csv missing: 1, examples: [1000]

order_line.order_id -> order_header.csv missing: 0, examples: []

order_line.product_id -> product.csv missing: 0, examples: []

