-- Total Revenue --
SELECT SUM(p.price * oi.quantity) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.id;

-- Number of Units Sold --
SELECT p.name, SUM(oi.quantity) AS total_sold
FROM products p
JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.name
ORDER BY total_sold DESC;

-- Total Spend per Customer --
SELECT u.name, SUM(p.price * oi.quantity) AS total_spent
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY u.name;

-- Revenue by Category --
SELECT p.category, SUM(p.price * oi.quantity) AS revenue
FROM products p
JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.category;

-- Highest Value Customer --
SELECT u.name, SUM(p.price * oi.quantity) AS total
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY u.name
ORDER BY total DESC
LIMIT 1;

-- Monthly Revenue Trend -- 
SELECT MONTH(o.order_date) AS month, 
       SUM(p.price * oi.quantity) AS revenue
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY MONTH(o.order_date);
