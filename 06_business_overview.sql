-- ANALYZE Business Overview
-- =====================================================
-- What I found: Business Overview
-- =====================================================
-- 1. The USA had the most offices (3 out of 7),
--    with San Francisco having the largest team (6 employees).
--
-- 2. Most orders were shipped (92.9%), showing a high order completion rate.
--
-- 3. Classic Cars generated the highest profit (1.45M),
--    contributing 40.3% of total product line profit.
--
-- 4. Trains generated the lowest profit, accounting for only 1.7%.
--
-- 5. The 2002 Suzuki XREO had the highest stock level (9,997 units).




-- ANALYZE offices

-- Countries with the most offices

SELECT country,count(officeCode)  as total_offices
from offices
GROUP by country
ORDER BY total_offices DESC;


-- Offices with the most employees

SELECT o.officeCode,
o.city,
o.country,
Count(e.employeeNumber) as employees_count
FROM offices o
JOIN employees e
on o.officeCode = e.officeCode
GROUP by o.officeCode,o.city,o.country
ORDER BY employees_count DESC;


-- Offices with the most customers

SELECT o.officeCode,
o.city,
o.country,
Count(c.customerNumber) as customer_count
FROM offices o
JOIN employees e
on o.officeCode = e.officeCode
JOIN customers c
ON c.salesRepEmployeeNumber = e.employeeNumber
GROUP by o.officeCode,o.city,o.country
ORDER BY customer_count DESC;


-- ANALYZE orders


-- What share of orders falls into each status?

SELECT status, COUNT(*) AS orders,
       ROUND(COUNT(*) / SUM(COUNT(*)) OVER () * 100, 1) AS pct
FROM orders GROUP BY status ORDER BY orders DESC;

-- Completed orders (Shipped or Resolved) 

SELECT Count(distinct orderNumber) 
FROM orders 
WHERE status in ('Shipped','Resolved');

-- Orders in process or on hold

SELECT Count(distinct orderNumber) 
FROM orders 
WHERE status in ('In process','On Hold');

-- Cancelled orders

SELECT Count(distinct orderNumber) 
FROM orders 
WHERE status in ('Cancelled');


-- Disputed orders

SELECT Count(distinct orderNumber) 
FROM orders 
WHERE status in ('Disputed');



-- ANALYZE products

-- which product line earns the most profit?

With  Rank_productLine AS
(
SELECT productLine,
Round(Sum(od.quantityOrdered *(od.priceEach - p.buyPrice)),1) as total_profit
FROM products p
Join orderdetails od
ON p.productCode = od.productCode
JOIN orders o
ON o.orderNumber=od.orderNumber
WHERE o.status in ('Shipped','Resolved')
GROUP by productLine
), Top_rank as(
    SELECT
    DENSE_RANK() OVER (order by total_profit DESC) as ranking, 
    productLine,
    total_profit,
    ROUND(total_profit / SUM(total_profit) OVER () * 100, 1) AS profit_share_pct 
    FROM Rank_productLine
) SELECT * FROM Top_rank ORDER BY total_profit DESC;


-- Number of Products in Each Product Line

SELECT productLine,
COUNT(productCode) AS total_products
FROM products GROUP by productLine 
ORDER BY total_products DESC;


-- Which products have the highest stock? 

SELECT productName,quantityInStock 
from classicmodels_staging.products
ORDER BY quantityInStock DESC;

-- Which products have the highest stock? line

SELECT productLine,
       SUM(quantityInStock) AS total_in_stock
FROM products
GROUP BY productLine
ORDER BY total_in_stock DESC;