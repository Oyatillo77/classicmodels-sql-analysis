-- ANALYZE Profits with Date
-- =====================================================
-- What I found: Profit Trends
-- =====================================================
-- 1. Total profit increased by 33.6% from 2003 to 2004.
--
-- 2. Sales decreased by 3.5% in May compared to April 2003.
--
-- 3. November 2004 had the highest monthly profit (384.6K),
--    followed by October (202.5K).
--
-- 4. Profit increased by 89.9% in November but dropped
--    by 56.5% in December.


-- Yearly profit and growth

SELECT 
    YEAR(orderDate) AS year, 
    ROUND(Sum(od.quantityOrdered*(od.priceEach - p.buyPrice))) as total_profit, 
    ROUND(
    (Sum(od.quantityOrdered*(od.priceEach - p.buyPrice))
        - LAG(Sum(od.quantityOrdered*(od.priceEach - p.buyPrice)), 1) OVER (ORDER BY YEAR(orderDate)))
    / LAG(Sum(od.quantityOrdered*(od.priceEach - p.buyPrice)), 1) OVER (ORDER BY YEAR(orderDate))
    * 100
, 1) AS year_increase_percentage
from 
    orders o
JOIN orderdetails od
ON o.orderNumber = od.orderNumber
JOIN products p 
    ON p.productCode = od.productCode
where 
    Year(orderDate) in (2003,2004) AND o.status IN ('Shipped', 'Resolved') 
Group by 
    Year(orderDate)
order by 
    Year(orderDate) ;


-- Monthly sales and month-over-month growth

SELECT 
    MONTH(o.orderDate) AS month, -- number of month
    ROUND(Sum(od.priceEach*od.quantityOrdered)) as total_sales, -- total sales column
    ROUND((Sum(od.priceEach*od.quantityOrdered)-LAG(sum(od.priceEach*od.quantityOrdered),1) -- month sales diffrent
    OVER(Order BY MONTH(o.orderDate))) / LAG(Sum(od.priceEach*od.quantityOrdered),1) -- dividion by PM sales
    Over(order by month(o.orderDate))  * 100,1 )AS mon_increase_percentage-- Percentage
from 
    orders o
Join orderdetails od
ON o.orderNumber = od.orderNumber
where 
    Year(o.orderDate) = 2003 AND MONTH(o.orderDate) IN(4,5) AND o.status IN ('Shipped', 'Resolved')-- for month of A pril and May
Group by 
    Month(o.orderDate)
ORDER BY 
    Month(o.orderDate) ;


-- Monthly Profit Ranking & Growth Comparison

WITH Rank_month AS
(
SELECT 
"All" as order_year,
YEAR(o.orderDate) as period_number,
CAST(YEAR(o.orderDate) AS CHAR) AS month,
Round(Sum(od.quantityOrdered*(od.priceEach - p.buyPrice)),1) as total_profit
FROM orders o
Join orderdetails od
ON o.orderNumber = od.orderNumber
JOIN products p
ON p.productCode= od.productCode
WHERE  o.status IN ('Shipped', 'Resolved')
GROUP BY 2,3

UNION ALL
SELECT 
CAST(Year(o.orderDate)as CHAR) as order_year,
MONTH(o.orderDate) AS period_number,
MONTHNAME(o.orderDate) AS month,
Round(Sum(od.quantityOrdered*(od.priceEach - p.buyPrice)),1) as total_profit
FROM orders o
Join orderdetails od
ON o.orderNumber = od.orderNumber
JOIN products p
ON p.productCode= od.productCode
WHERE  o.status IN ('Shipped', 'Resolved')
GROUP BY 1,2,3

),top_rank as(
    SELECT
    order_year,
    DENSE_RANK() OVER (
        PARTITION BY order_year
        Order BY total_profit DESC) as ranking,   
     period_number, 
    month,
    total_profit,
        LAG(total_profit) OVER (
            PARTITION BY order_year
            ORDER BY period_number 
        ) AS previous_month_profit

    FROM rank_month
), profit_change As(
    SELECT order_year, ranking,month,total_profit,  
     ROUND(
        (total_profit - previous_month_profit)
        / NULLIF(previous_month_profit, 0) * 100,
        1
    ) AS profit_difference_percentage
    FROM top_rank 
    
) SELECT * FROM profit_change;


