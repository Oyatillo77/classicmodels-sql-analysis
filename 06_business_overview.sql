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
DESCRIBE orders;

-- Countries with the most offices

SELECT country,count(distinct officeCode)  as total_offices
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

-- offieces counts
SELECT 
"All" as order_year,
count(officeCode)  as total_offices
from offices 

UNION ALL

SELECT 
CAST(Year(o.orderDate)as CHAR) as order_year,
count(distinct off.officeCode)  as total_offices
from offices off
JOIN employees  e
on  e.officeCode = off.officeCode
JOIN customers c
ON c.salesRepEmployeeNumber = e.employeeNumber
JOIN orders o
ON  o.customerNumber = c.customerNumber
GROUP BY order_year;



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




-- total products 
SELECT 
'All' as order_year,
COUNT(distinct od.productCode) 
FROM orderdetails od
JOIN orders o ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped','Resolved')

UNION ALL 
SELECT CAST(Year(o.orderDate)as CHAR) as order_year,
COUNT(distinct p.productCode)
FROM products p
JOIN orderdetails od 
ON od.productCode = p.productCode
JOIN orders o
ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped', 'Resolved')
GROUP BY order_year;

-- total product line
SELECT 
'All' as order_year,
COUNT(distinct p.productLine)  as total_product_line
FROM products p 
JOIN orderdetails od
ON p.productCode = od.productCode
JOIN orders o ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped','Resolved')

UNION ALL 
SELECT CAST(Year(o.orderDate)as CHAR) as order_year,
COUNT(distinct p.productLine)  as total_product_line
FROM products p
JOIN orderdetails od 
ON od.productCode = p.productCode
JOIN orders o
ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped', 'Resolved')
GROUP BY order_year;



-- total sold products
SELECT 
"All" as order_year,
SUM(od.quantityOrdered) AS total_sold
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped','Resolved')

UNION ALL 
SELECT
CAST(Year(o.orderDate) as CHAR)as order_year,
SUM(od.quantityOrdered) AS total_sold
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON o.orderNumber = od.orderNumber
WHERE o.status IN ('Shipped','Resolved')
GROUP BY order_year;


-- total product in stock
SELECT 'All' AS order_year,
       SUM(quantityInStock) AS total_stock
FROM products

UNION ALL

SELECT CAST(y.yr AS CHAR) AS order_year,
       (SELECT SUM(quantityInStock) FROM products)
       + COALESCE((
           SELECT SUM(od.quantityOrdered)
           FROM orderdetails od
           JOIN orders o ON o.orderNumber = od.orderNumber
           WHERE o.status IN ('Shipped','Resolved')
             AND YEAR(o.orderDate) > y.yr
       ), 0) AS total_stock
FROM (SELECT DISTINCT YEAR(orderDate) AS yr FROM orders) y;


-- Top 5 Best-Selling Products units
WITH sales AS (
    SELECT 'All' AS order_year,
           p.productCode,
           p.productName,
           SUM(od.quantityOrdered) AS total_sold
    FROM products p
    JOIN orderdetails od ON p.productCode = od.productCode
    JOIN orders o ON o.orderNumber = od.orderNumber
    WHERE o.status IN ('Shipped','Resolved')
    GROUP BY p.productCode, p.productName

    UNION ALL

    SELECT CAST(YEAR(o.orderDate) AS CHAR) AS order_year,
           p.productCode,
           p.productName,
           SUM(od.quantityOrdered) AS total_sold
    FROM products p
    JOIN orderdetails od ON p.productCode = od.productCode
    JOIN orders o ON o.orderNumber = od.orderNumber
    WHERE o.status IN ('Shipped','Resolved')
    GROUP BY CAST(YEAR(o.orderDate) AS CHAR), p.productCode, p.productName
),
ranked AS (
    SELECT order_year,
           productName,
           total_sold,
           ROW_NUMBER() OVER (PARTITION BY order_year ORDER BY total_sold DESC) AS rn
    FROM sales
)
SELECT order_year, productName, total_sold
FROM ranked
WHERE rn <= 5;


-- total payments recived 
SELECT 
"All" as order_year,
ROUND(SUM(p.amount)) as total_amount
FROM payments p

UNION ALL 
SELECT 
CAST(Year(paymentDate)as CHAR) as order_year,
ROUND(SUM(p.amount)) as total_amount
FROM payments  p
GROUP BY order_year;


-- total ravenue
SELECT 
       "All" order_year,
       Round(Sum(od.quantityOrdered*od.priceEach)) as total_ravenue
       FROM orderdetails od
       JOIN orders o
       ON o.orderNumber=od.orderNumber
       WHERE o.status IN ('Shipped', 'Resolved')

       UNION ALL 
       SELECT 
       CAST(Year(o.orderDate)as CHAR) order_year,
       Round(Sum(od.quantityOrdered*od.priceEach)) as total_ravenue
       FROM orderdetails od
       JOIN orders o
       ON o.orderNumber=od.orderNumber
       WHERE o.status IN ('Shipped', 'Resolved')
       GROUP BY order_year;



-- total profit
SELECT 
"All" as order_year,
ROUND(Sum(od.quantityOrdered*(od.priceEach - pd.buyPrice))) as total_profit
FROM orderdetails od
JOIN products pd
ON od.productCode = pd.productCode
JOIN orders o
ON od.orderNumber =o.orderNumber
WHERE o.status IN ('Shipped', 'Resolved')

UNION ALL 
SELECT 
CAST(Year(o.orderDate)as CHAR) as order_year,
ROUND(Sum(od.quantityOrdered*(od.priceEach - pd.buyPrice))) as total_profit
FROM orders  o
JOIN orderdetails od
ON o.orderNumber = od.orderNumber
JOIN products pd
ON od.productCode = pd.productCode
WHERE o.status IN ('Shipped', 'Resolved')
GROUP BY order_year;

-- debt
SELECT
    order_year,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(SUM(payments), 2) AS total_amount,
    ROUND(SUM(revenue) - SUM(payments), 2) AS outstanding_balance
FROM (
    SELECT
        'All' AS order_year,
        SUM(od.quantityOrdered * od.priceEach) AS revenue,
        0 AS payments
    FROM orderdetails od
    JOIN orders o
        ON o.orderNumber = od.orderNumber
    WHERE o.status IN ('Shipped', 'Resolved')

    UNION ALL

    SELECT
        CAST(YEAR(o.orderDate) AS CHAR) AS order_year,
        SUM(od.quantityOrdered * od.priceEach) AS revenue,
        0 AS payments
    FROM orderdetails od
    JOIN orders o
        ON o.orderNumber = od.orderNumber
    WHERE o.status IN ('Shipped', 'Resolved')
    GROUP BY order_year

    UNION ALL

    SELECT
        'All' AS order_year,
        0 AS revenue,
        SUM(p.amount) AS payments
    FROM payments p

    UNION ALL

    SELECT
        CAST(YEAR(p.paymentDate) AS CHAR) AS order_year,
        0 AS revenue,
        SUM(p.amount) AS payments
    FROM payments p
    GROUP BY order_year
) AS financials
GROUP BY order_year;


