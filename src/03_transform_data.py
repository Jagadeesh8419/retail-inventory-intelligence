from pathlib import Path
import pandas as pd

BASE_DIR = Path(__file__).resolve().parents[1]

RAW_DIR = BASE_DIR / "data/raw/Maven Toys Data"
OUTPUT_DIR = BASE_DIR / "data/processed"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

tables = ["products", "stores", "sales", "inventory", "calendar"]

for table in tables:

    df = pd.read_csv(RAW_DIR / f"{table}.csv")

    original_count = len(df)

    # Standardize column names
    df.columns = df.columns.str.strip().str.lower()

    # Clean text columns
    for column in df.select_dtypes(include="object").columns:
        df[column] = df[column].str.strip()

    # Convert currency columns
    if table == "products":

        for column in ["product_cost", "product_price"]:
            df[column] = pd.to_numeric(
                df[column]
                .str.replace("$", "", regex=False)
                .str.replace(",", "", regex=False),
                errors="raise"
            )

            if df[column].isna().any() or (df[column] < 0).any():
                raise ValueError(f"Invalid currency: {column}")

    # Convert date columns
    for column in ["date", "store_open_date"]:

        if column in df.columns:
            df[column] = pd.to_datetime(
                df[column], errors="raise"
            ).dt.strftime("%Y-%m-%d")

    # Validate transformed data
    assert len(df) == original_count
    assert df.isnull().sum().sum() == 0

    # Save processed files
    df.to_csv(OUTPUT_DIR / f"{table}.csv", index=False)

    print(f"{table}: {original_count:,} records processed")

print("\nData transformation completed successfully!")