-- Day6 | Shakthi | Adapted practice assignment
-- Day 6 - Set 1: Retail Sales Reporting (SQL Server 2025)

CREATE DATABASE RetailSalesDB;
GO
USE RetailSalesDB;
GO

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    city        VARCHAR(60)  NOT NULL
);

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category     VARCHAR(60)  NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id),
    order_date  DATE NOT NULL
);

CREATE TABLE order_items (
    item_id    INT PRIMARY KEY,
    order_id   INT NOT NULL REFERENCES orders(order_id),
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity   INT NOT NULL,
    discount   DECIMAL(10,2) NULL -- NULL when no discount applied
);

CREATE TABLE payments (
    payment_id   INT PRIMARY KEY,
    order_id     INT NOT NULL REFERENCES orders(order_id),
    paid_amount  DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL
);

INSERT INTO customers VALUES
(1, 'Arjun Nair',   'Chennai'),
(2, 'Meera Joshi',  'Bengaluru'),
(3, 'Vikram Singh', 'Hyderabad'),
(4, 'Ananya Rao',   'Chennai'); -- no orders

INSERT INTO products VALUES
(101, 'USB-C Hub',       'Electronics', 1500.00),
(102, 'Mechanical Keyb', 'Electronics', 3500.00),
(103, 'Desk Lamp',       'Home',        1200.00),
(104, 'Coffee Mug',      'Home',         400.00),
(105, 'Notebook Pack',   'Stationery',   250.00),
(106, 'Wireless Mouse',  'Electronics',  900.00);

INSERT INTO orders VALUES
(1001, 1, '2026-08-10'),
(1002, 1, '2026-08-22'),
(1003, 1, '2026-09-05'),
(1004, 1, '2026-09-18'),
(1005, 2, '2026-09-18'),
(1006, 3, '2026-09-25'); -- unpaid order

INSERT INTO order_items VALUES
(1, 1001, 101, 2, 100.00),
(2, 1001, 104, 1, NULL),
(3, 1002, 102, 1, 200.00),
(4, 1003, 103, 2, NULL),
(5, 1004, 106, 3, 150.00),
(6, 1005, 102, 2, NULL),
(7, 1006, 105, 4, NULL);

INSERT INTO payments VALUES
(501, 1001, 3300.00, '2026-08-10'),
(502, 1002, 3300.00, '2026-08-22'),
(503, 1003, 2400.00, '2026-09-05'),
(504, 1004, 2550.00, '2026-09-18'),
(505, 1005, 7000.00, '2026-09-18');
GO

-- Q1: Top-5 products by revenue
SELECT TOP 5
    p.product_id,
    p.product_name,
    ROUND(SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)), 2) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

-- Q2: Month-wise sales
SELECT
    FORMAT(o.order_date, 'yyyy-MM') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)), 2) AS monthly_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY FORMAT(o.order_date, 'yyyy-MM')
ORDER BY sales_month;

-- Q3: Customers with more than 3 orders (HAVING)
SELECT
    c.customer_id,
    UPPER(c.full_name) AS customer_name,
    COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(o.order_id) > 3;

-- Q4: Average basket value per city
SELECT
    c.city,
    ROUND(AVG(order_totals.basket_value), 2) AS avg_basket_value
FROM customers c
JOIN (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)) AS basket_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    GROUP BY o.order_id, o.customer_id
) order_totals ON c.customer_id = order_totals.customer_id
GROUP BY c.city;

-- Q5: Orders without payment (LEFT JOIN)
SELECT
    o.order_id,
    CONCAT(UPPER(c.full_name), ' (', c.city, ')') AS customer_label,
    FORMAT(o.order_date, 'dd-MMM-yyyy') AS formatted_order_date,
    DATEDIFF(DAY, o.order_date, '2026-10-01') AS days_pending
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments pay ON o.order_id = pay.order_id
WHERE pay.payment_id IS NULL;

-- Q6: Customers with no orders
SELECT
    c.customer_id,
    c.full_name,
    c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q7: Product-category revenue share (%)
SELECT
    p.category,
    ROUND(SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)), 2) AS category_revenue,
    ROUND(
        SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)) * 100.0 /
        SUM(SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0))) OVER (),
        2
    ) AS revenue_share_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q8: Day with the highest sales
SELECT TOP 1
    o.order_date,
    ROUND(SUM(oi.quantity * p.unit_price - ISNULL(oi.discount, 0)), 2) AS daily_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY o.order_date
ORDER BY daily_sales DESC;

-- Task 3: Demonstrate NULL behaviour in COUNT(*), COUNT(column), and AVG
SELECT
    COUNT(*)        AS total_line_items,
    COUNT(discount) AS items_with_discount,
    ROUND(AVG(discount), 2)            AS avg_discount_ignoring_nulls,
    ROUND(AVG(ISNULL(discount, 0)), 2) AS avg_discount_treating_null_as_zero
FROM order_items;
GO
