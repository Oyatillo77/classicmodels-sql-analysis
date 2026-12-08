--  ANALYZE Customers 
-- =====================================================
-- What I found: customers
-- =====================================================
-- 1. The USA is by far the biggest market: 36 of our 122 customers (about 30%).
--    Add Germany and France and we get 61 customers, exactly half of everyone.
--
-- 2. Profit is even more uneven than customers. Just two customers,
--    Euro+ Shopping Channel (281K) and Mini Gifts Distributors (232K),
--    bring in about 514K. That is more than the customers ranked 3 to 10
--    bring together (488K).
--
-- 3. So the business leans on a few big buyers. If we lose one of the top 2,
--    we would feel it right away.
--
-- 4. Small side note: 7 customers have no sales rep assigned at all.


-- Total number of customers.
SELECT count(*) FROM customers;

-- Average credit limit
SELECT ROUND(AVG(creditLimit), 1) AS avg_credit_limit FROM customers;


-- Top 5 countries by number of customers

WITH Country_rank AS (
    SELECT
        country,
        COUNT(*) AS country_count
    FROM customers
    GROUP BY country
),
top_rank AS (
    SELECT
        DENSE_RANK() OVER (
            ORDER BY country_count DESC
        ) AS ranking,
        country,
        country_count
    FROM Country_rank
)
SELECT *
FROM top_rank
WHERE ranking <= 5;


-- Top 10 customers by Total Payment Amount

SELECT customerName, ROUND(SUM(p.amount),2) as payment
FROM customers c
JOIN payments p
ON c.customerNumber = p.customerNumber
GROUP BY c.customerNumber
ORDER BY Sum(p.amount) DESC
LIMIT 10;



-- Top 3 cities by number of customers

WITH Rank_top AS ( 
    SELECT 
        city,
        COUNT(*) AS city_count
    FROM customers
    GROUP BY city
),
city_rank AS (
    SELECT
    DENSE_RANK() OVER (
            ORDER BY city_count DESC
        ) AS Ranking,
        city,
        city_count
    FROM Rank_top
)
SELECT *
FROM city_rank
WHERE Ranking <= 3
ORDER BY Ranking ;


-- Top 10 customers by Credit Limit

SELECT 
    ROW_NUMBER() OVER (Order by creditLimit DESC) as rank_no, 
    customerName,country ,creditLimit
    FROM customers 
    ORDER BY creditLimit DESC
    LIMIT 10;


-- Top 10 customers by profit

SELECT c.customerNumber,c.customerName, ROUND(Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)),1) as profit
FROM customers c
JOIN orders o
ON c.customerNumber = o.customerNumber
JOIN orderdetails od
ON o.orderNumber = od.orderNumber
Join products p
on od.productCode = p.productCode
WHERE o.status IN ('Shipped', 'Resolved')
GROUP by c.customerNumber, c.customerName
ORDER BY  Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) DESC
LIMIT 10;


