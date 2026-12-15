-- =====================================================================
-- SQL PRACTICE (MySQL)
-- Databases: sql_store, sql_invoicing, sql_hr, sql_inventory
-- Run create-databases.sql first, then run these queries one at a time.
-- =====================================================================

USE sql_store;

-- 1. SELECT -------------------------------------------------------------
-- All columns
SELECT * FROM customers;

-- Chosen columns, a calculation and an alias
SELECT name, unit_price, unit_price * 1.1 AS new_price
FROM products;

-- Unique values only
SELECT DISTINCT state FROM customers;

-- 2. WHERE --------------------------------------------------------------
SELECT first_name, last_name, points
FROM customers
WHERE points > 2000;

SELECT * FROM orders
WHERE order_date >= '2018-01-01';

-- 3. AND ----------------------------------------------------------------
SELECT first_name, birth_date, points
FROM customers
WHERE birth_date > '1985-01-01' AND points > 1000;

-- 4. OR -----------------------------------------------------------------
-- AND is evaluated before OR, so brackets make the logic clear
SELECT first_name, state, points
FROM customers
WHERE state = 'VA' OR (state = 'FL' AND points > 300);

-- 5. NOT ----------------------------------------------------------------
SELECT first_name, birth_date, points
FROM customers
WHERE NOT (birth_date > '1990-01-01' OR points > 1000);

-- 6. IN -----------------------------------------------------------------
SELECT first_name, state
FROM customers
WHERE state IN ('VA', 'FL', 'GA');

SELECT name, quantity_in_stock
FROM products
WHERE quantity_in_stock NOT IN (49, 38, 70);

-- 7. BETWEEN (includes both ends) ---------------------------------------
SELECT first_name, points
FROM customers
WHERE points BETWEEN 1000 AND 3000;

SELECT first_name, birth_date
FROM customers
WHERE birth_date BETWEEN '1990-01-01' AND '2000-01-01';

-- 8. LIKE ( % = any number of characters, _ = exactly one ) -------------
SELECT first_name, last_name FROM customers
WHERE last_name LIKE 'B%';

SELECT first_name, last_name FROM customers
WHERE last_name LIKE '_____y';          -- six letters ending in y

SELECT first_name, address FROM customers
WHERE address LIKE '%trail%' OR address LIKE '%avenue%';

-- 9. IS NULL ------------------------------------------------------------
SELECT first_name, phone FROM customers
WHERE phone IS NULL;

-- Orders not yet shipped
SELECT order_id, order_date, shipped_date FROM orders
WHERE shipped_date IS NULL;

-- 10. ORDER BY ----------------------------------------------------------
SELECT first_name, state, points
FROM customers
ORDER BY state, points DESC;

SELECT order_id, product_id, quantity * unit_price AS total_price
FROM order_items
WHERE order_id = 2
ORDER BY total_price DESC;

-- 11. LIMIT -------------------------------------------------------------
-- Top 3 customers by points
SELECT first_name, points
FROM customers
ORDER BY points DESC
LIMIT 3;

-- Skip 6 rows, then show 3
SELECT * FROM customers
ORDER BY customer_id
LIMIT 6, 3;

-- 12. INNER JOIN --------------------------------------------------------
SELECT o.order_id, o.order_date, c.first_name, c.last_name
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id;

SELECT oi.order_id, p.name, oi.quantity, oi.unit_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;

-- 13. INNER JOIN ACROSS DATABASES ---------------------------------------
SELECT oi.order_id, p.name, p.quantity_in_stock, oi.quantity
FROM sql_store.order_items oi
JOIN sql_inventory.products p ON oi.product_id = p.product_id;

-- 14. SELF INNER JOIN ---------------------------------------------------
-- Each employee with their manager
USE sql_hr;

SELECT e.employee_id, e.first_name AS employee, m.first_name AS manager
FROM employees e
JOIN employees m ON e.reports_to = m.employee_id;

-- 15. JOINING MULTIPLE TABLES -------------------------------------------
USE sql_store;

SELECT o.order_id, o.order_date, c.first_name, os.name AS status
FROM orders o
JOIN customers c       ON o.customer_id = c.customer_id
JOIN order_statuses os ON o.status = os.order_status_id
ORDER BY o.order_id;

USE sql_invoicing;

SELECT p.date, p.invoice_id, p.amount, c.name AS client, pm.name AS method
FROM payments p
JOIN clients c          ON p.client_id = c.client_id
JOIN payment_methods pm ON p.payment_method = pm.payment_method_id;

-- 16. COMPOUND JOIN (two join conditions) -------------------------------
USE sql_store;

SELECT oi.order_id, oi.product_id, oi.quantity, n.note
FROM order_items oi
LEFT JOIN order_item_notes n      -- LEFT keeps every item (an inner join returns no rows here)
    ON  oi.order_id = n.order_id
    AND oi.product_id = n.product_id;

-- 17. IMPLICIT JOIN (join written in WHERE) -----------------------------
-- Leaving out the WHERE here would produce a cross join
SELECT o.order_id, c.first_name
FROM orders o, customers c
WHERE o.customer_id = c.customer_id;

-- 18. OUTER JOIN (LEFT / RIGHT) -----------------------------------------
-- All customers, including those with no orders
SELECT c.customer_id, c.first_name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

-- All shippers, using RIGHT JOIN
SELECT s.name AS shipper, o.order_id
FROM orders o
RIGHT JOIN shippers s ON o.shipper_id = s.shipper_id
ORDER BY s.name;

-- Several outer joins together
SELECT c.first_name, o.order_id, s.name AS shipper
FROM customers c
LEFT JOIN orders o   ON c.customer_id = o.customer_id
LEFT JOIN shippers s ON o.shipper_id = s.shipper_id
ORDER BY c.first_name;

-- 19. OUTER JOIN ACROSS DATABASES ---------------------------------------
-- All inventory products, even ones never ordered
SELECT p.product_id, p.name, oi.order_id, oi.quantity
FROM sql_inventory.products p
LEFT JOIN sql_store.order_items oi ON p.product_id = oi.product_id
ORDER BY p.product_id;

-- 20. SELF OUTER JOIN ---------------------------------------------------
-- Includes the top manager, who reports to nobody
USE sql_hr;

SELECT e.employee_id, e.first_name AS employee, m.first_name AS manager
FROM employees e
LEFT JOIN employees m ON e.reports_to = m.employee_id;

-- 21. USING CLAUSE (same column name in both tables) --------------------
USE sql_store;

SELECT o.order_id, c.first_name, s.name AS shipper
FROM orders o
JOIN customers c USING (customer_id)
LEFT JOIN shippers s USING (shipper_id);

-- Two columns in USING
SELECT order_id, product_id, n.note
FROM order_items
LEFT JOIN order_item_notes n USING (order_id, product_id);  -- notes show as NULL

-- 22. NATURAL JOIN ------------------------------------------------------
-- MySQL matches all same-named columns automatically, so use with care
SELECT o.order_id, c.first_name
FROM orders o
NATURAL JOIN customers c;

-- 23. CROSS JOIN (every combination) ------------------------------------
SELECT s.name AS shipper, p.name AS product
FROM shippers s
CROSS JOIN products p
ORDER BY s.name, p.name;

-- 24. UNION -------------------------------------------------------------
-- Label orders as Active or Archived
SELECT order_id, order_date, 'Active' AS label
FROM orders
WHERE order_date >= '2019-01-01'
UNION
SELECT order_id, order_date, 'Archived' AS label
FROM orders
WHERE order_date < '2019-01-01';

-- Customer tiers by points
SELECT first_name, points, 'Bronze' AS tier FROM customers WHERE points < 2000
UNION
SELECT first_name, points, 'Silver' AS tier FROM customers WHERE points BETWEEN 2000 AND 3000
UNION
SELECT first_name, points, 'Gold' AS tier FROM customers WHERE points > 3000
ORDER BY first_name;

-- 25. AGGREGATE FUNCTIONS -----------------------------------------------
USE sql_invoicing;

SELECT
    MAX(invoice_total)        AS highest,
    MIN(invoice_total)        AS lowest,
    ROUND(AVG(invoice_total), 2) AS average,
    SUM(invoice_total)        AS total,
    COUNT(*)                  AS all_invoices,
    COUNT(payment_date)       AS with_payment_date,   -- NULLs are not counted
    COUNT(DISTINCT client_id) AS clients_billed
FROM invoices;

-- 26. GROUP BY ----------------------------------------------------------
SELECT client_id, COUNT(*) AS invoices, SUM(invoice_total) AS total_sales
FROM invoices
GROUP BY client_id
ORDER BY total_sales DESC;

-- Group by two columns
SELECT p.date, pm.name AS method, SUM(p.amount) AS total_payments
FROM payments p
JOIN payment_methods pm ON p.payment_method = pm.payment_method_id
GROUP BY p.date, pm.name
ORDER BY p.date;

-- 27. HAVING (filters groups; WHERE filters rows) -----------------------
SELECT client_id, COUNT(*) AS invoices, SUM(invoice_total) AS total_sales
FROM invoices
GROUP BY client_id
HAVING total_sales > 500 AND invoices > 3;

-- Customers in Virginia who spent more than $30
USE sql_store;

SELECT c.customer_id, c.first_name, SUM(oi.quantity * oi.unit_price) AS spent
FROM customers c
JOIN orders o       USING (customer_id)
JOIN order_items oi USING (order_id)
WHERE c.state = 'VA'
GROUP BY c.customer_id, c.first_name
HAVING spent > 30;

-- 28. ROLLUP (adds subtotal and grand total rows) -----------------------
USE sql_invoicing;

SELECT client_id, SUM(invoice_total) AS total_sales
FROM invoices
GROUP BY client_id WITH ROLLUP;

SELECT c.state, c.city, SUM(i.invoice_total) AS total_sales
FROM invoices i
JOIN clients c USING (client_id)
GROUP BY c.state, c.city WITH ROLLUP;

-- 29. SUBQUERIES --------------------------------------------------------
-- Products more expensive than product 3
USE sql_store;

SELECT *
FROM products
WHERE unit_price > (
    SELECT unit_price
    FROM products
    WHERE product_id = 3
);

-- Employees who earn more than the average
USE sql_hr;

SELECT *
FROM employees
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
);

-- 30. IN OPERATOR -------------------------------------------------------
-- Products that have never been ordered
USE sql_store;

SELECT *
FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id
    FROM order_items
);

-- 31. SUBQUERIES VS JOINS -----------------------------------------------
-- Clients without invoices (subquery version)
USE sql_invoicing;

SELECT *
FROM clients
WHERE client_id NOT IN (
    SELECT DISTINCT client_id
    FROM invoices
);

-- 32. ALL KEYWORD -------------------------------------------------------
-- Invoices larger than every invoice of client 3
USE sql_invoicing;

SELECT *
FROM invoices
WHERE invoice_total > ALL (
    SELECT invoice_total
    FROM invoices
    WHERE client_id = 3
);

-- 33. ANY KEYWORD -------------------------------------------------------
-- Clients with at least 2 invoices
USE sql_invoicing;

SELECT *
FROM clients
WHERE client_id = ANY (
    SELECT client_id
    FROM invoices
    GROUP BY client_id
    HAVING COUNT(*) >= 2
);

-- 34. CORRELATED SUBQUERIES ---------------------------------------------
-- Employees who earn more than the average in their own office
-- (the subquery runs once for each employee)
USE sql_hr;

SELECT *
FROM employees e
WHERE salary > (
    SELECT AVG(salary)
    FROM employees
    WHERE office_id = e.office_id
);

-- 35. EXISTS OPERATOR ---------------------------------------------------
-- Products that have never been ordered
USE sql_store;

SELECT *
FROM products p
WHERE NOT EXISTS (
    SELECT product_id
    FROM order_items
    WHERE product_id = p.product_id
);

-- 36. SUBQUERIES IN THE SELECT CLAUSE -----------------------------------
-- Each invoice compared with the average invoice
USE sql_invoicing;

SELECT
    invoice_id,
    invoice_total,
    (SELECT AVG(invoice_total) FROM invoices) AS invoice_avg,
    invoice_total - (SELECT invoice_avg) AS difference
FROM invoices;

-- 37. SUBQUERIES IN THE FROM CLAUSE -------------------------------------
-- Each client's total sales compared with the average invoice
-- (a subquery in FROM needs an alias)
USE sql_invoicing;

SELECT *
FROM (
    SELECT
        client_id,
        name,
        (SELECT SUM(invoice_total)
         FROM invoices
         WHERE client_id = c.client_id) AS totalsales,
        (SELECT AVG(invoice_total)
         FROM invoices) AS avg,
        (SELECT totalsales - avg) AS difference
    FROM clients c
) AS sales_summary
WHERE totalsales IS NOT NULL;
