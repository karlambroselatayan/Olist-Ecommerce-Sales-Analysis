-- ============================================
-- SCHEMA — Olist E-Commerce Analysis
-- ============================================
-- Table definitions, primary keys, and foreign keys.
-- Run this after loading the raw Olist CSVs, or use it
-- to create empty tables before importing.

-- ============================================
-- 1. Customers
-- ============================================
CREATE TABLE "Customers" (
  customer_id TEXT PRIMARY KEY,
  customer_unique_id TEXT,
  customer_zip_code_prefix TEXT,
  customer_city TEXT,
  customer_state TEXT
);

-- ============================================
-- 2. Sellers
-- ============================================
CREATE TABLE "Sellers" (
  seller_id TEXT PRIMARY KEY,
  seller_zip_code_prefix TEXT,
  seller_city TEXT,
  seller_state TEXT
);

-- ============================================
-- 3. Products
-- ============================================
CREATE TABLE "Products" (
  product_id TEXT PRIMARY KEY,
  product_category_name TEXT,
  product_name_length NUMERIC,
  product_description_length NUMERIC,
  product_photos_qty NUMERIC,
  product_weight_g NUMERIC,
  product_length_cm NUMERIC,
  product_height_cm NUMERIC,
  product_width_cm NUMERIC
);

-- ============================================
-- 4. Orders
-- ============================================
CREATE TABLE "Orders" (
  order_id TEXT PRIMARY KEY,
  customer_id TEXT NOT NULL,
  order_status TEXT,
  order_purchase_timestamp TIMESTAMP,
  order_approved_at TIMESTAMP,
  order_delivered_carrier_date TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES "Customers"(customer_id)
);

-- ============================================
-- 5. Order_items
-- ============================================
-- Note: order_item_id is only a sequence WITHIN an order,
-- not globally unique — the real key is the combination below.
CREATE TABLE "Order_items" (
  order_id TEXT NOT NULL,
  order_item_id INT NOT NULL,
  product_id TEXT,
  seller_id TEXT,
  shipping_limit_date TIMESTAMP,
  price NUMERIC(12,2),
  freight_value NUMERIC(12,2),
  PRIMARY KEY (order_id, order_item_id),
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id),
  FOREIGN KEY (product_id) REFERENCES "Products"(product_id),
  FOREIGN KEY (seller_id) REFERENCES "Sellers"(seller_id)
);

-- ============================================
-- 6. Order_Payments
-- ============================================
-- Note: order_id alone isn't unique — a single order can have
-- multiple payment rows (installments, split payments).
-- Real key is (order_id, payment_sequential).
CREATE TABLE "Order_Payments" (
  order_id TEXT NOT NULL,
  payment_sequential INT NOT NULL,
  payment_type TEXT,
  payment_installments INT,
  payment_value NUMERIC(12,2),
  PRIMARY KEY (order_id, payment_sequential),
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id)
);

-- ============================================
-- 7. Order_Reviews
-- ============================================
CREATE TABLE "Order_Reviews" (
  review_id TEXT PRIMARY KEY,
  order_id TEXT NOT NULL,
  review_score INT,
  review_comment_title TEXT,
  review_comment_message TEXT,
  review_creation_date TIMESTAMP,
  review_answer_timestamp TIMESTAMP,
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id)
);

-- ============================================
-- 8. Geolocation
-- ============================================
-- Note: no natural unique key — a single zip prefix maps to many
-- lat/lng points. Uses a surrogate key instead of a natural PK.
CREATE TABLE "Geolocation" (
  id SERIAL PRIMARY KEY,
  geolocation_zip_code_prefix TEXT,
  geolocation_lat NUMERIC,
  geolocation_lng NUMERIC,
  geolocation_city TEXT,
  geolocation_state TEXT
);

CREATE INDEX idx_geo_zip ON "Geolocation"(geolocation_zip_code_prefix);

-- ============================================
-- INDEXES (join performance on FK columns)
-- ============================================
CREATE INDEX idx_orders_customer ON "Orders"(customer_id);
CREATE INDEX idx_orderitems_order ON "Order_items"(order_id);
CREATE INDEX idx_orderitems_product ON "Order_items"(product_id);
CREATE INDEX idx_orderitems_seller ON "Order_items"(seller_id);
CREATE INDEX idx_payments_order ON "Order_Payments"(order_id);
CREATE INDEX idx_reviews_order ON "Order_Reviews"(order_id);