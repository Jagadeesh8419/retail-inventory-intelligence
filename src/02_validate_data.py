from pathlib import Path
import pandas as pd

path = (
    Path(__file__).resolve().parents[1]
    / "data" / "raw" / "Maven Toys Data"
)

sales = pd.read_csv(path / "sales.csv")
products = pd.read_csv(path / "products.csv")
stores = pd.read_csv(path / "stores.csv")
inventory = pd.read_csv(path / "inventory.csv")
calendar = pd.read_csv(path / "calendar.csv")

print("Duplicate Primary Keys:")
print("Sales:", sales["Sale_ID"].duplicated().sum())
print("Products:", products["Product_ID"].duplicated().sum())
print("Stores:", stores["Store_ID"].duplicated().sum())
print("Calendar:", calendar["Date"].duplicated().sum())

print("Inventory:", inventory.duplicated(
    subset=["Store_ID", "Product_ID"]
).sum())

print("\nInvalid Values:")
print("Non-positive sales units:", (sales["Units"] <= 0).sum())
print("Negative stock:", (inventory["Stock_On_Hand"] < 0).sum())
print("Zero stock:", (inventory["Stock_On_Hand"] == 0).sum())

print("\nReferential Integrity:")
for name, df in [("Sales", sales), ("Inventory", inventory)]:
    print(name, "invalid products:",
          (~df["Product_ID"].isin(products["Product_ID"])).sum())

    print(name, "invalid stores:",
          (~df["Store_ID"].isin(stores["Store_ID"])).sum())

print("\nDate Validation:")
dates = pd.to_datetime(sales["Date"], errors="coerce")

print("Invalid sales dates:", dates.isna().sum())
print("First sales date:", dates.min())
print("Last sales date:", dates.max())

print("\nProduct Cost and Price Samples:")
print(products[["Product_Cost", "Product_Price"]].head())

print("\nInventory Coverage:")
print("Possible store-product combinations:",
      len(stores) * len(products))
print("Recorded inventory combinations:", len(inventory))

# Stop pipeline if critical validation fails

checks = [
    sales["Sale_ID"].is_unique,
    products["Product_ID"].is_unique,
    stores["Store_ID"].is_unique,
    calendar["Date"].is_unique,
    not inventory.duplicated(
        ["store_id", "product_id"]
    ).any() if "store_id" in inventory.columns else
    not inventory.duplicated(
        ["Store_ID", "Product_ID"]
    ).any(),
    (sales["Units"] > 0).all(),
    (inventory["Stock_On_Hand"] >= 0).all(),
    sales["Product_ID"].isin(products["Product_ID"]).all(),
    sales["Store_ID"].isin(stores["Store_ID"]).all(),
    inventory["Product_ID"].isin(products["Product_ID"]).all(),
    inventory["Store_ID"].isin(stores["Store_ID"]).all(),
    dates.notna().all(),
    dates.isin(pd.to_datetime(calendar["Date"])).all(),
    all(df.notna().all().all()
        for df in [sales, products, stores, inventory, calendar])
]

if not all(checks):
    raise ValueError("Critical data validation failed")

print("\nAll critical validation checks passed!")