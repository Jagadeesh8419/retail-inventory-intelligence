from pathlib import Path
import pandas as pd

DATA_DIR = (
    Path(__file__).resolve().parents[1]
    / "data" / "raw" / "Maven Toys Data"
)

for file in sorted(DATA_DIR.glob("*.csv")):

    df = pd.read_csv(file)

    print("\n" + "=" * 50)
    print("File:", file.name)
    print("Shape:", df.shape)

    print("\nColumns:")
    print(df.columns.tolist())

    print("\nData Types:")
    print(df.dtypes)

    print("\nMissing Values:")
    print(df.isnull().sum())

    print("\nDuplicate Rows:", df.duplicated().sum())