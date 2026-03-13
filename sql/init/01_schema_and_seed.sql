CREATE DATABASE IF NOT EXISTS sql_practice;
USE sql_practice;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  signup_date DATE NOT NULL,
  country VARCHAR(50) NOT NULL,
  segment VARCHAR(20) NOT NULL
);

CREATE TABLE categories (
  category_id INT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL
);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  category_id INT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date DATE NOT NULL,
  status VARCHAR(20) NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
  order_item_id BIGINT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE page_views (
  view_id BIGINT PRIMARY KEY,
  customer_id INT NOT NULL,
  viewed_at DATETIME NOT NULL,
  page_type VARCHAR(30) NOT NULL,
  device VARCHAR(20) NOT NULL,
  session_id BIGINT NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Home'),
(3, 'Sports'),
(4, 'Books'),
(5, 'Beauty');

DELIMITER $$

CREATE PROCEDURE seed_customers()
BEGIN
  DECLARE i INT DEFAULT 1;
  WHILE i <= 5000 DO
    INSERT INTO customers (customer_id, first_name, last_name, signup_date, country, segment)
    VALUES (
      i,
      CONCAT('First', i),
      CONCAT('Last', i),
      DATE_ADD('2019-01-01', INTERVAL (i MOD 1800) DAY),
      ELT((i MOD 6) + 1, 'US', 'CA', 'UK', 'DE', 'IN', 'AU'),
      ELT((i MOD 3) + 1, 'basic', 'plus', 'enterprise')
    );
    SET i = i + 1;
  END WHILE;
END$$

CREATE PROCEDURE seed_products()
BEGIN
  DECLARE i INT DEFAULT 1;
  WHILE i <= 1000 DO
    INSERT INTO products (product_id, product_name, category_id, price)
    VALUES (
      i,
      CONCAT('Product ', i),
      ((i - 1) MOD 5) + 1,
      ROUND(5 + (i MOD 200) * 1.35, 2)
    );
    SET i = i + 1;
  END WHILE;
END$$

CREATE PROCEDURE seed_orders_and_items()
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE item_count INT;
  DECLARE j INT;
  DECLARE oid BIGINT DEFAULT 1;

  WHILE i <= 30000 DO
    INSERT INTO orders (order_id, customer_id, order_date, status)
    VALUES (
      i,
      ((i - 1) MOD 5000) + 1,
      DATE_ADD('2021-01-01', INTERVAL (i MOD 1400) DAY),
      ELT((i MOD 4) + 1, 'completed', 'completed', 'shipped', 'cancelled')
    );

    SET item_count = (i MOD 4) + 1;
    SET j = 1;

    WHILE j <= item_count DO
      INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price)
      SELECT
        oid,
        i,
        p.product_id,
        ((i + j) MOD 5) + 1,
        p.price
      FROM products p
      WHERE p.product_id = (((i * 7) + (j * 13)) MOD 1000) + 1;

      SET oid = oid + 1;
      SET j = j + 1;
    END WHILE;

    SET i = i + 1;
  END WHILE;
END$$

CREATE PROCEDURE seed_page_views()
BEGIN
  DECLARE i BIGINT DEFAULT 1;
  WHILE i <= 200000 DO
    INSERT INTO page_views (view_id, customer_id, viewed_at, page_type, device, session_id)
    VALUES (
      i,
      ((i - 1) MOD 5000) + 1,
      DATE_ADD('2023-01-01 00:00:00', INTERVAL (i MOD 500000) SECOND),
      ELT((i MOD 5) + 1, 'home', 'search', 'product', 'cart', 'checkout'),
      ELT((i MOD 3) + 1, 'desktop', 'mobile', 'tablet'),
      FLOOR((i - 1) / 7) + 1
    );
    SET i = i + 1;
  END WHILE;
END$$

DELIMITER ;

CALL seed_customers();
CALL seed_products();
CALL seed_orders_and_items();
CALL seed_page_views();

DROP PROCEDURE seed_customers;
DROP PROCEDURE seed_products;
DROP PROCEDURE seed_orders_and_items;
DROP PROCEDURE seed_page_views;

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_page_views_customer_time ON page_views(customer_id, viewed_at);
CREATE INDEX idx_page_views_page_type ON page_views(page_type);
