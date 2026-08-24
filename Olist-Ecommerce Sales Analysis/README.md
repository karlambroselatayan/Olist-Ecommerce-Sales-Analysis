# Olist E-Commerce Sales Analysis

SQL analysis of the Olist Brazilian e-commerce dataset — revenue trends, customer segmentation, and delivery performance, built on a cleaned relational Postgres schema.

## Overview

This project analyzes ~100k orders from Olist, a Brazilian e-commerce marketplace, to answer core business questions around revenue growth, customer value, retention, and delivery performance. The raw dataset required meaningful cleaning — resolving composite-key issues, orphaned foreign key references, and type mismatches — before a relational schema could be built in PostgreSQL (hosted on Supabase). Analysis was done entirely in SQL using CTEs, window functions, and multi-table joins.

Query results were exported from Supabase as CSVs and visualized in Python. To reproduce: run the queries in `sql/03_analysis.sql`, export each result to `/data`, then run `olist_analysis.ipynb` top to bottom.

**Tools:** PostgreSQL, Supabase, Python (pandas, matplotlib), Jupyter
**Dataset:** [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)

## Data model

The dataset consists of 7 relational tables covering customers, orders, order items, products, sellers, payments, and reviews.

```
Customers ─┬─< Orders ─┬─< Order_items >─┬─ Products
           │            │                 └─ Sellers
           │            ├─< Order_Payments
           │            └─< Order_Reviews
           └─ (Geolocation: standalone lookup, joined loosely via zip prefix)
```

Full schema definitions: [`sql/01_schema.sql`](sql/01_schema.sql)

## Data cleaning

Real-world exports rarely load cleanly. Key issues found and resolved:

| Issue | Table(s) | Fix |
|---|---|---|
| Composite key mistaken for single-column PK | `Order_Payments`, `Order_items` | Rebuilt PK as `(order_id, payment_sequential)` / `(order_id, order_item_id)` |
| No natural unique key | `Geolocation` | Removed PK constraint, added regular index for join performance |
| Missing PK despite unique values | `Customers` | Added explicit primary key on `customer_id` |
| Orphaned foreign key references | `Order_items`, `Order_Payments` | Removed rows referencing non-existent `order_id`s in `Orders` |
| Column loaded as `text` instead of `timestamp` | `Orders.order_delivered_customer_date` | Cast column to `timestamp` |

Full cleaning script: [`sql/02_cleaning.sql`](sql/02_cleaning.sql)

## Business questions & findings

### 1. What's the monthly revenue trend, and where are the growth/decline periods?
[`sql/03_analysis.sql`](sql/03_analysis.sql#L1) · Chart: `monthly_revenue.png`
> **Insight:** Revenue grew consistently through most of the tracked period, with a noticeable slowdown toward the final months — worth investigating whether this reflects seasonality, a data cutoff, or an operational issue. 

### 2. Which product categories drive the most revenue vs. the most orders?
Chart: `top_categories.png`
> **Insight:** A handful of categories drive most orders, but a few lower-volume categories punch above their weight in revenue — suggesting different pricing tiers may call for different strategies.

### 3. Who are the top 10% of customers by total spend?
Chart: `top_customers_distribution.png`
> **Insight:** The top-spending decile is dominated by high-value single purchases rather than frequent repeat buyers — meaning "top customer" here reflects order size, not loyalty. 

### 4. What percentage of customers are repeat buyers vs. one-time purchasers?
Chart: `repeat_customers.png`
> **Insight:** The vast majority of customers are one-time purchasers, with repeat buyers making up a small minority — a signal that retention, not just acquisition, is worth investing in. 

### 5. Is there a relationship between delivery time and review score?
Chart: `delivery_vs_review.png`
> **Insight:** Orders delivered after the estimated date show a noticeably lower average review score than on-time orders — delivery reliability appears to be a real driver of customer satisfaction. 

### 6. What payment methods are most common, and does payment type correlate with order value?
Chart: `payment_methods.png`
> **Insight:** Credit card is the clear preferred payment method by volume, and orders paid in more installments tend to have higher average value — suggesting installment options may enable larger purchases. 

## Repo structure

```
/sql
  01_schema.sql       -- table definitions, primary/foreign keys
  02_cleaning.sql      -- data cleaning and integrity fixes
  03_analysis.sql      -- business question queries
/data
  *.csv                -- exported query results (not committed if large; see .gitignore)
olist_analysis.ipynb   -- notebook loading CSVs and generating charts
README.md
```
