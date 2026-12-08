-- ANALYZE Countries
-- =====================================================
-- What I found: Countries
-- =====================================================
-- 1. The USA generated the highest total payments (3.04M)
--    and total profit (1.23M).
--
-- 2. Denmark had the highest average customer credit limit (102.1K).
--
-- 3. Germany had the most customers with zero credit limit (10).


-- Top 5 Countries by Average Credit Limit

With rank_model AS
    (
    SELECT 
    country,
   Avg(creditLimit) as avg_credit_limit
    FROM customers 
    GROUP by country
    ), country_rank AS(
        Select
            DENSE_RANK() OVER (order BY avg_credit_limit DESC) as ranking, 
            country,
            ROUND(avg_credit_limit,1) as avg_credit_limit
            FROM rank_model
    ) SELECT * FROM country_rank 
    WHERE ranking<=5;

-- Countries with zero-credit-limit customers
SELECT 
    country,
    COUNT(creditLimit) as cty_count
    FROM customers 
    WHERE creditLimit = 0
    GROUP by country 
    ORDER BY cty_count DESC ;


-- Total payments by country
SELECT country, ROUND(Sum(p.amount),2) as amount
FROM customers c
Left JOIN payments p
ON c.customerNumber = p.customerNumber 
GROUP by country ORDER BY Sum(p.amount) DESC;


-- Profit by country
SELECT country,
    ROUND(Sum(od.quantityOrdered * (od.priceEach - p.buyPrice)),2) as profit
    FROM customers c
  JOIN orders o 
    ON c.customerNumber = o.customerNumber
  JOIN orderdetails od 
    ON o.orderNumber = od.orderNumber
  JOIN products p 
    ON p.productCode = od.productCode
    WHERE o.status IN ('Shipped', 'Resolved')
    GROUP by country
    ORDER BY Sum(od.quantityOrdered * (od.priceEach - p.buyPrice)) DESC
   