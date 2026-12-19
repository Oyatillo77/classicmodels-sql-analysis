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
    'All' as order_year,
    country,
    Avg(creditLimit) as avg_credit_limit
    FROM customers 
    GROUP by country

    UNION ALL

    SELECT 
    CAST(Year(o.orderDate)as CHAR) as order_year,
    country,
    Avg(c.creditLimit) as avg_credit_limit
    FROM customers c
    JOIN orders o
    ON o.customerNumber=c.customerNumber
    GROUP by order_year,country
    ), country_rank AS(
        Select
            DENSE_RANK() OVER (    PARTITION BY order_year
            ORDER BY avg_credit_limit DESC
            ) as ranking, 
            order_year,
            country,
            ROUND(avg_credit_limit,1) as avg_credit_limit
            FROM rank_model
    ) SELECT * FROM country_rank 
    WHERE ranking<=5;

-- Countries with zero-credit-limit customers

WITH rank_country as (
  SELECT 
    "All" as order_year,
    country,
    COUNT(creditLimit) as cty_count
    FROM customers 
    WHERE creditLimit = 0
    GROUP by country


    UNION ALL 

    SELECT 
    CAST(Year(o.orderDate)as CHAR) as order_year,
    country,
    COUNT(creditLimit) as cty_count
    FROM customers c
    join orders o
    on o.customerNumber = c.customerNumber
    WHERE creditLimit = 0
    GROUP by order_year,country
   
),ranks as( 
  SELECT 
DENSE_RANK() OVER (order BY cty_count DESC) as ranking ,
order_year,
country, 
cty_count 
FROM rank_country
) select * FROM ranks 
WHERE ranking<=2 
ORDER BY ranking,order_year DESC ;

-- Total payments by country
SELECT country, ROUND(Sum(p.amount),2) as amount
FROM customers c
Left JOIN payments p
ON c.customerNumber = p.customerNumber 
GROUP by country ORDER BY Sum(p.amount) DESC ;


-- Profit by country
WITH country_profit as(
  SELECT 
'All' as order_year,
country,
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
   
    UNION ALL
    SELECT CAST(Year(o.orderDate)as CHAR) as order_year,
country,
    ROUND(Sum(od.quantityOrdered * (od.priceEach - p.buyPrice)),2) as profit
    FROM customers c
  JOIN orders o 
    ON c.customerNumber = o.customerNumber
  JOIN orderdetails od 
    ON o.orderNumber = od.orderNumber
  JOIN products p 
    ON p.productCode = od.productCode
    WHERE o.status IN ('Shipped', 'Resolved')
    GROUP by country,order_year
), country_rank as (
  SELECT *,Dense_Rank() over
   (PARTITION by order_year ORDER BY profit DESC)as ranking
   FROM country_profit

)select * from country_rank
WHERE ranking<=5
ORDER BY order_year,ranking;
  
 






   