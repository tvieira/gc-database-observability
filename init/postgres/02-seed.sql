\c shop;

INSERT INTO categories (name, parent_id, description) VALUES
  ('Electronics', NULL, 'Electronic devices'),
  ('Computers', 1, 'Laptops and desktops'),
  ('Phones', 1, 'Smartphones'),
  ('Books', NULL, 'Physical and digital books'),
  ('Fiction', 4, 'Novels and stories'),
  ('Non-Fiction', 4, 'Educational books'),
  ('Clothing', NULL, 'Apparel'),
  ('Home', NULL, 'Home goods'),
  ('Toys', NULL, 'Toys and games'),
  ('Sports', NULL, 'Sports equipment');

INSERT INTO customers (email, first_name, last_name, phone)
SELECT
  'user' || n || '@example.com',
  (ARRAY['Alice','Bob','Carol','David','Eve','Frank','Grace','Henry','Ivy','Jack'])[1 + (n % 10)],
  (ARRAY['Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis'])[1 + (n % 8)],
  '+1-555-' || lpad(n::text, 4, '0')
FROM generate_series(1, 200) n;

INSERT INTO products (name, description, price, category_id, sku)
SELECT
  'Product ' || n,
  'Description for product ' || n,
  round((10 + random() * 990)::numeric, 2),
  1 + (n % 10),
  'SKU-' || lpad(n::text, 6, '0')
FROM generate_series(1, 150) n;

INSERT INTO inventory (product_id, warehouse, quantity)
SELECT id,
       (ARRAY['WH-EAST','WH-WEST','WH-CENTRAL'])[1 + (id % 3)],
       floor(random() * 500)::int
FROM products;

INSERT INTO addresses (customer_id, street, city, state, zip, country)
SELECT
  id,
  floor(random() * 9999)::text || ' Main St',
  (ARRAY['Austin','Seattle','Denver','Miami','Boston'])[1 + (id % 5)],
  (ARRAY['TX','WA','CO','FL','MA'])[1 + (id % 5)],
  lpad(floor(random() * 99999)::text, 5, '0'),
  'USA'
FROM customers;

INSERT INTO orders (customer_id, status, total)
SELECT
  1 + floor(random() * 200)::int,
  (ARRAY['pending','paid','shipped','delivered'])[1 + (n % 4)],
  round((20 + random() * 500)::numeric, 2)
FROM generate_series(1, 300) n;

INSERT INTO order_items (order_id, product_id, quantity, price)
SELECT
  1 + floor(random() * 300)::int,
  1 + floor(random() * 150)::int,
  1 + floor(random() * 5)::int,
  round((10 + random() * 200)::numeric, 2)
FROM generate_series(1, 500) n;

INSERT INTO reviews (product_id, customer_id, rating, comment)
SELECT
  1 + floor(random() * 150)::int,
  1 + floor(random() * 200)::int,
  1 + floor(random() * 5)::int,
  (ARRAY['Great product','Not bad','Loved it','Would not buy again','Excellent value'])[1 + floor(random() * 5)::int]
FROM generate_series(1, 250) n;
