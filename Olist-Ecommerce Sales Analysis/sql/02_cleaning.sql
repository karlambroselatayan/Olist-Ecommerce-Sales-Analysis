-- ============================================
-- DATA CLEANING SCRIPT — Olist E-Commerce Project
-- ============================================

-- 1. Remove orphaned Order_items rows 
--    (order_id values with no matching row in Orders)
DELETE FROM "Order_items" oi
WHERE NOT EXISTS (
  SELECT 1 FROM "Orders" o WHERE o.order_id = oi.order_id
);

-- 2. Remove orphaned Order_Payments rows
--    (same issue — order_id referencing a non-existent order)
DELETE FROM "Order_Payments" op
WHERE NOT EXISTS (
  SELECT 1 FROM "Orders" o WHERE o.order_id = op.order_id
);

-- 3. Remove orphaned Order_Reviews rows, if present
--    (run the check first — you may not have hit this one)
DELETE FROM "Order_Reviews" orv
WHERE NOT EXISTS (
  SELECT 1 FROM "Orders" o WHERE o.order_id = orv.order_id
);

-- ============================================
-- SCHEMA / TYPE FIXES
-- ============================================

-- 4. Fix Order_Payments primary key
--    order_id alone isn't unique — a payment can have multiple 
--    installment rows per order. Real key is (order_id, payment_sequential)
ALTER TABLE "Order_Payments" DROP CONSTRAINT IF EXISTS "Order_Payments_pkey";
ALTER TABLE "Order_Payments" ADD PRIMARY KEY (order_id, payment_sequential);

-- 5. Fix Order_items primary key
--    order_item_id is only a sequence WITHIN an order, not globally unique
ALTER TABLE "Order_items" ADD PRIMARY KEY (order_id, order_item_id);
-- (if table already existed with a bad PK, drop it first — 
--  constraint name will vary, check with the query below)

-- 6. Fix Geolocation — no natural unique key
--    Chose to leave without a PK, added a regular index instead
CREATE INDEX IF NOT EXISTS idx_geo_zip ON "Geolocation"(geolocation_zip_code_prefix);

-- 7. Add missing PK on Customers (was unique but unconstrained)
ALTER TABLE "Customers" ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_id);

-- 8. Fix order_delivered_customer_date type
--    Loaded as text instead of timestamp, breaking date comparisons
ALTER TABLE "Orders" 
  ALTER COLUMN order_delivered_customer_date TYPE timestamp 
  USING order_delivered_customer_date::timestamp;

-- ============================================
-- FOREIGN KEYS (added after cleaning orphans above)
-- ============================================

ALTER TABLE "Orders"
  ADD CONSTRAINT fk_orders_customer
  FOREIGN KEY (customer_id) REFERENCES "Customers"(customer_id);

ALTER TABLE "Order_items"
  ADD CONSTRAINT fk_orderitems_order
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id);

ALTER TABLE "Order_items"
  ADD CONSTRAINT fk_orderitems_product
  FOREIGN KEY (product_id) REFERENCES "Products"(product_id);

ALTER TABLE "Order_items"
  ADD CONSTRAINT fk_orderitems_seller
  FOREIGN KEY (seller_id) REFERENCES "Sellers"(seller_id);

ALTER TABLE "Order_Payments"
  ADD CONSTRAINT fk_payments_order
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id);

ALTER TABLE "Order_Reviews"
  ADD CONSTRAINT fk_reviews_order
  FOREIGN KEY (order_id) REFERENCES "Orders"(order_id);

-- ============================================
-- INDEXES (for join performance)
-- ============================================

CREATE INDEX idx_orders_customer ON "Orders"(customer_id);
CREATE INDEX idx_orderitems_order ON "Order_items"(order_id);
CREATE INDEX idx_orderitems_product ON "Order_items"(product_id);
CREATE INDEX idx_orderitems_seller ON "Order_items"(seller_id);
CREATE INDEX idx_payments_order ON "Order_Payments"(order_id);
CREATE INDEX idx_reviews_order ON "Order_Reviews"(order_id);