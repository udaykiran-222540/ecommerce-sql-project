-- creating indexes --
CREATE INDEX idx_user_id ON orders(user_id);
CREATE INDEX idx_product_id ON order_items(product_id);
CREATE INDEX idx_order_id ON order_items(order_id);

-- subqueries --
SELECT name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- users who spent more than average --
SELECT u.name
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY u.name
HAVING SUM(p.price * oi.quantity) > (
    SELECT AVG(total_spent)
    FROM (
        SELECT SUM(p.price * oi.quantity) AS total_spent
        FROM orders o
        JOIN order_items oi ON o.id = oi.order_id
        JOIN products p ON oi.product_id = p.id
        GROUP BY o.user_id
    ) AS temp
);

-- WINDOW FUNCTIONS --
-- Rank customers by spending -- 
SELECT u.name,
       SUM(p.price * oi.quantity) AS total_spent,
       RANK() OVER (ORDER BY SUM(p.price * oi.quantity) DESC) AS rank_no
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY u.name;

-- Top 2 products per category --
SELECT *
FROM (
    SELECT p.category, p.name,
           SUM(oi.quantity) AS total_sold,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity) DESC) AS rnk
    FROM products p
    JOIN order_items oi ON p.id = oi.product_id
    GROUP BY p.category, p.name
) AS ranked
WHERE rnk <= 2;
-- Repeat customers --
SELECT u.name, COUNT(o.id) AS total_orders
FROM users u
JOIN orders o ON u.id = o.user_id
GROUP BY u.name
HAVING COUNT(o.id) > 1;

-- Most valuable category --
SELECT p.category, SUM(p.price * oi.quantity) AS revenue
FROM products p
JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC
LIMIT 1;

-- Daily revenue trend --
SELECT o.order_date, SUM(p.price * oi.quantity) AS revenue
FROM orders o
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
GROUP BY o.order_date;
