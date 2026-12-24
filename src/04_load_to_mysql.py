import csv
import mysql.connector
from pathlib import Path
from getpass import getpass

DATA_DIR = (
    Path(__file__).resolve().parents[1]
    / "data" / "processed"
)

BATCH_SIZE = 5000

tables = {
    "products": [
        "product_id", "product_name",
        "product_category", "product_cost", "product_price"
    ],
    "stores": [
        "store_id", "store_name", "store_city",
        "store_location", "store_open_date"
    ],
    "calendar": ["date"],
    "sales": [
        "sale_id", "date", "store_id", "product_id", "units"
    ],
    "inventory": [
        "store_id", "product_id", "stock_on_hand"
    ]
}

password = getpass("Enter MySQL password: ")

connection = mysql.connector.connect(
    host="localhost",
    port=3306,
    user="root",
    password=password,
    database="retail_inventory",
    autocommit=False
)

cursor = connection.cursor()

try:

    # Prevent accidental duplicate loading
    for table in tables:
        cursor.execute(f"SELECT COUNT(*) FROM `{table}`")

        if cursor.fetchone()[0] > 0:
            raise ValueError(f"{table} already contains data")

    # Load tables in dependency order
    for table, columns in tables.items():

        print(f"\nLoading {table}...")

        placeholders = ", ".join(["%s"] * len(columns))
        column_names = ", ".join(f"`{c}`" for c in columns)

        query = (
            f"INSERT INTO `{table}` ({column_names}) "
            f"VALUES ({placeholders})"
        )

        batch = []
        total = 0

        with open(
            DATA_DIR / f"{table}.csv",
            encoding="utf-8",
            newline=""
        ) as file:

            reader = csv.DictReader(file)

            for row in reader:
                batch.append(tuple(row[c] for c in columns))

                if len(batch) >= BATCH_SIZE:
                    cursor.executemany(query, batch)
                    total += len(batch)
                    batch.clear()

            if batch:
                cursor.executemany(query, batch)
                total += len(batch)

        cursor.execute(f"SELECT COUNT(*) FROM `{table}`")
        actual = cursor.fetchone()[0]

        if actual != total:
            raise ValueError(f"Record count mismatch: {table}")

        print(f"{table}: {actual:,} records loaded")

    connection.commit()

    print("\nAll tables loaded successfully!")

except Exception as error:

    connection.rollback()
    print("Loading failed:", error)
    raise

finally:

    cursor.close()
    connection.close()