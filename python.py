import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

# Load Excel file
df = pd.read_csv("coffee_shop_sales.csv")

# Preview
print(df.head())

# Add a total sales column
df["total_sales"] = df["unit_price"] * df["transaction_qty"]

# 1. Total Sales by Month
# Convert to datetime safely
df["transaction_date"] = pd.to_datetime(df["transaction_date"], errors="coerce")

# Now extract month and day
df["month"] = df["transaction_date"].dt.month
df["day"] = df["transaction_date"].dt.day

# 2. Top 5 Best-Selling Products
top_products = df.groupby("product_category")["transaction_qty"].sum().sort_values(ascending=False).head(5)
print("Top 5 Products:\n", top_products)

# 3. Sales by Store Location
store_sales = df.groupby("store_location")["total_sales"].sum()
print("Sales by Store Location:\n", store_sales)

# 4. NumPy Example: Average Sales Per Transaction
avg_sales = np.mean(df["total_sales"])
print("Average Sales per Transaction:", avg_sales)


# Add Total Sales column
df["total_sales"] = df["unit_price"] * df["transaction_qty"]
df["date"] = pd.to_datetime(df["transaction_date"])
df["month"] = df["date"].dt.month
df["day"] = df["date"].dt.day
df["hour"] = pd.to_datetime(df["transaction_time"], format='%H:%M:%S').dt.hour

#  Daily Sales Trend
daily_sales = df.groupby("date")["total_sales"].sum()
plt.figure(figsize=(10,5))
daily_sales.plot(kind="line", marker="o")
plt.title("Daily Sales Trend")
plt.xlabel("Date")
plt.ylabel("Sales ($)")
plt.show()

# 2. Peak Sales Hours
plt.figure(figsize=(8,5))
df.groupby("hour")["transaction_qty"].sum().plot(kind="bar")
plt.title("Sales by Hour of Day")
plt.xlabel("Hour")
plt.ylabel("Quantity Sold")
plt.show()


# category-wise Average Order Value
category_aov = df.groupby("product_category")["total_sales"].mean()
sns.barplot(x=category_aov.index, y=category_aov.values, palette="viridis")
plt.title("Average Order Value by Category")
plt.xlabel("Product Category")
plt.ylabel("Average Order Value ($)")
plt.show()

#  NumPy: Basic Stats
print("Max Sale in Single Transaction:", np.max(df["total_sales"]))
print("Min Sale in Single Transaction:", np.min(df["total_sales"]))
print("Standard Deviation of Sales:", np.std(df["total_sales"]))

