import csv
import random
import string
from faker import Faker
from datetime import datetime, timedelta
import os

fake = Faker()

DATA_DIR = os.path.join(os.path.dirname(__file__), '../data')

# Helper to introduce data quality issues
def introduce_issues(value, issue_type):
    if issue_type == 'email':
        # Remove @ or domain
        if '@' in value:
            return value.replace('@', '')
        return value + 'bad'
    elif issue_type == 'country':
        return random.choice(['USA', 'US', 'United States', 'U.S.A.', 'U.S.'])
    return value

def generate_customers(n=1000, issue_pct=0.1):
    customers = []
    for i in range(n):
        name = fake.first_name()
        surname = fake.last_name()
        phone = fake.phone_number()
        email = fake.email()
        address = fake.address().replace('\n', ', ')
        country = fake.country()
        age = random.randint(18, 80)
        gender = random.choice(['Male', 'Female', 'Other'])
        # Introduce issues in 10%
        if random.random() < issue_pct:
            if random.random() < 0.5:
                email = introduce_issues(email, 'email')
            else:
                country = introduce_issues(country, 'country')
        customers.append([name, surname, phone, email, address, country, age, gender])
    return customers

def generate_products(n=300, issue_pct=0.05):
    categories = ['Smartphones', 'Laptops', 'Headphones', 'Cameras', 'Accessories', 'Wearables']
    suppliers = ['Apple', 'Samsung', 'HP', 'Dell', 'Sony', 'Bose', 'Canon', 'Nikon', 'Google', 'Microsoft']
    products = []
    for i in range(1, n+1):
        pname = fake.word().capitalize() + ' ' + random.choice(['Pro', 'Max', 'Plus', 'Mini', 'X', 'Elite', 'Go', 'Air'])
        category = random.choice(categories)
        supplier = random.choice(suppliers)
        list_price = round(random.uniform(50, 4000), 2)
        selling_price = round(list_price * random.uniform(0.7, 1.0), 2)
        # 5% data issues
        if random.random() < issue_pct:
            if random.random() < 0.5:
                pname = pname.lower()  # unstandardized
            else:
                selling_price = 'N/A'  # invalid price
        products.append([i, pname, category, supplier, selling_price, list_price])
    return products

def generate_order_headers(n=10000, customer_count=1000):
    selling_channels = ['Online', 'In-Store']
    regions = ['North America', 'Europe', 'Asia', 'South America', 'Africa', 'Oceania']
    start_date = datetime.now() - timedelta(days=3*365)
    orders = []
    for i in range(1, n+1):
        customer_id = random.randint(1, customer_count)
        order_date = start_date + timedelta(days=random.randint(0, 3*365), seconds=random.randint(0, 86400))
        order_date_str = order_date.strftime('%Y-%m-%d %H:%M:%S')
        selling_channel = random.choice(selling_channels)
        region = random.choice(regions)
        orders.append([i, customer_id, order_date_str, selling_channel, region])
    return orders

def generate_order_lines(order_headers, product_count=300):
    lines = []
    line_id = 1
    for order in order_headers:
        order_id = order[0]
        num_lines = random.randint(1, 5)
        used_products = set()
        for _ in range(num_lines):
            product_id = random.randint(1, product_count)
            # Avoid duplicate product in same order
            while product_id in used_products:
                product_id = random.randint(1, product_count)
            used_products.add(product_id)
            quantity = random.randint(1, 10)
            # For simplicity, use random price (simulate join to product)
            selling_price = round(random.uniform(10, 4000), 2)
            lines.append([order_id, line_id, product_id, quantity, selling_price])
            line_id += 1
    return lines

def write_csv(filename, header, rows):
    with open(os.path.join(DATA_DIR, filename), 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        writer.writerow(header)
        writer.writerows(rows)

def main():
    os.makedirs(DATA_DIR, exist_ok=True)
    print('Generating customers...')
    customers = generate_customers()
    write_csv('customer.csv', ['name','surname','phone','email','address','country','age','gender'], customers)
    print('Generating products...')
    products = generate_products()
    write_csv('product.csv', ['product_id','product_name','product_category','product_supplier','selling_price','list_price'], products)
    print('Generating order headers...')
    order_headers = generate_order_headers()
    write_csv('order_header.csv', ['order_id','customer_id','order_date','selling_channel','region'], order_headers)
    print('Generating order lines...')
    order_lines = generate_order_lines(order_headers)
    write_csv('order_line.csv', ['order_id','order_line_id','product_id','quantity','selling_price'], order_lines)
    print('Done!')

if __name__ == '__main__':
    main()
