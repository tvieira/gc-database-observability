USE shop;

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
  CONCAT('user', n, '@example.com'),
  ELT(1 + (n MOD 10), 'Alice','Bob','Carol','David','Eve','Frank','Grace','Henry','Ivy','Jack'),
  ELT(1 + (n MOD 8), 'Smith','Johnson','Williams','Brown','Jones','Garcia','Miller','Davis'),
  CONCAT('+1-555-', LPAD(n, 4, '0'))
FROM (
  SELECT a.n + b.n*10 + c.n*100 AS n
  FROM (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2) c
) nums
WHERE n BETWEEN 1 AND 200;

INSERT INTO products (name, description, price, category_id, sku)
SELECT
  CONCAT('Product ', n),
  CONCAT('Description for product ', n),
  ROUND(10 + RAND()*990, 2),
  1 + (n MOD 10),
  CONCAT('SKU-', LPAD(n, 6, '0'))
FROM (
  SELECT a.n + b.n*10 + c.n*100 AS n
  FROM (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
       (SELECT 0 n UNION SELECT 1) c
) nums
WHERE n BETWEEN 1 AND 150;

INSERT INTO inventory (product_id, warehouse, quantity)
SELECT id, ELT(1 + (id MOD 3), 'WH-EAST','WH-WEST','WH-CENTRAL'), FLOOR(RAND()*500) FROM products;

INSERT INTO addresses (customer_id, street, city, state, zip, country)
SELECT
  id,
  CONCAT(FLOOR(RAND()*9999), ' Main St'),
  ELT(1 + (id MOD 5), 'Austin','Seattle','Denver','Miami','Boston'),
  ELT(1 + (id MOD 5), 'TX','WA','CO','FL','MA'),
  LPAD(FLOOR(RAND()*99999), 5, '0'),
  'USA'
FROM customers;

INSERT INTO orders (customer_id, status, total)
SELECT
  1 + FLOOR(RAND()*200),
  ELT(1 + (n MOD 4), 'pending','paid','shipped','delivered'),
  ROUND(20 + RAND()*500, 2)
FROM (
  SELECT a.n + b.n*10 + c.n*100 AS n
  FROM (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2) c
) nums
WHERE n BETWEEN 1 AND 300;

INSERT INTO order_items (order_id, product_id, quantity, price)
SELECT
  1 + FLOOR(RAND()*300),
  1 + FLOOR(RAND()*150),
  1 + FLOOR(RAND()*5),
  ROUND(10 + RAND()*200, 2)
FROM (
  SELECT a.n + b.n*10 + c.n*100 AS n
  FROM (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4) c
) nums
WHERE n BETWEEN 1 AND 500;

INSERT INTO reviews (product_id, customer_id, rating, comment)
SELECT
  1 + FLOOR(RAND()*150),
  1 + FLOOR(RAND()*200),
  1 + FLOOR(RAND()*5),
  ELT(1 + FLOOR(RAND()*5), 'Great product','Not bad','Loved it','Would not buy again','Excellent value')
FROM (
  SELECT a.n + b.n*10 + c.n*100 AS n
  FROM (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) a,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2 UNION SELECT 3 UNION SELECT 4 UNION SELECT 5 UNION SELECT 6 UNION SELECT 7 UNION SELECT 8 UNION SELECT 9) b,
       (SELECT 0 n UNION SELECT 1 UNION SELECT 2) c
) nums
WHERE n BETWEEN 1 AND 250;
