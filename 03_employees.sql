-- ANALYZE employees
-- =====================================================
-- What I found: employees
-- =====================================================
-- 1. Gerard Hernandez generated the highest total profit (444.2K),
--    followed by Leslie Jennings (409.8K).
--
-- 2. Leslie Jennings achieved the highest average profit per customer (68.3K),
--    indicating stronger average customer profitability among the employees analyzed.
--
-- 3. Barry Jones had the largest customer portfolio, with 20 assigned customers,
--    but did not rank among the top 5 employees by total profit.
--
-- 4. The results show that having more assigned customers does not necessarily
--    lead to higher profit. Customer volume and customer profitability
--    are two different performance indicators.



-- Top 10 Employees by Completed Orders

With rank_model AS
(
SELECT CONCAT(firstName,' ',lastName) as full_name, 
COUNT(DISTINCT o.orderNumber) as Order_number
FROM employees e
JOIN customers  c
ON e.employeeNumber=c.salesRepEmployeeNumber 
JOIN orders o
ON c.customerNumber = o.customerNumber
WHERE o.status in ('Shipped', 'Resolved') and c.salesRepEmployeeNumber IS NOT NULL
GROUP BY e.employeeNumber, full_name
), rank_top as (
    SELECT 
    DENSE_RANK() over (Order by Order_number DESC) as ranking,
    full_name, 
    Order_number
    FROM rank_model
) SELECT * FROM rank_top WHERE ranking<=10;



-- Top 5 employees by profit

Select 
DENSE_RANK() OVER (Order by Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) DESC) as Ranking,
CONCAT(firstName,' ',lastName)as full_name,ROUND(Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)),1) as profit
FROM employees e
JOIN customers c
ON c.salesRepEmployeeNumber = e.EmployeeNumber
JOIN orders o
ON o.customerNumber = c.customerNumber
JOIN orderdetails od
ON od.orderNumber = o.orderNumber
Join products p
on od.productCode=p.productCode
WHERE o.status IN ('Shipped', 'Resolved')  and  c.salesRepEmployeeNumber IS NOT NULL
GROUP BY e.employeeNumber, e.firstName, e.lastName
ORDER BY Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) DESC
LIMIT 5;


-- Average profit per customer with completed orders

SELECT 
DENSE_RANK() OVER (Order by Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) / Count(distinct c.customerNumber) DESC) as Ranking,
CONCAT(firstName,' ',lastName)as full_name,
ROUND(Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) / Count(distinct c.customerNumber),1) as avg_profit
FROM employees e
JOIN customers c
ON c.salesRepEmployeeNumber = e.EmployeeNumber
JOIN orders o
ON o.customerNumber = c.customerNumber
JOIN orderdetails od
ON od.orderNumber = o.orderNumber
Join products p
on od.productCode=p.productCode
WHERE o.status IN ('Shipped', 'Resolved')
GROUP BY e.employeeNumber, e.firstName, e.lastName
ORDER BY Sum(od.quantityOrdered*(od.priceEach-p.buyPrice)) / Count(distinct c.customerNumber) DESC
LIMIT 5;


-- Top 5 employees by total credit limit of their customers

WITH Rank_emp AS(
    SELECT
    COALESCE(
        Concat(e.firstName, ' ', e.lastName),
        'Unassigned'
    ) as sales_rep,
    COUNT(customerNumber) AS total_customers,
    SUM(creditLimit) AS total_credit_limit
    FROM customers c
    JOIN employees e
    ON c.salesRepEmployeeNumber = e.employeeNumber
    GROUP BY c.salesRepEmployeeNumber, e.firstName, e.lastName
), Top_rank as(
    SELECT 
     DENSE_RANK() OVER (order by total_credit_limit DESC) as ranking,
     sales_rep,
     total_customers,
     total_credit_limit FROM Rank_emp
) SELECT * FROM Top_rank 
WHERE ranking<=5
ORDER BY ranking
;


-- Top 5 employees by number of customers

WITH Rank_emp AS(
    SELECT
    COALESCE(
        Concat(e.firstName, ' ', e.lastName),
        'Unassigned'
    ) as sales_rep,
    COUNT(customerNumber) AS total_customers,
    SUM(creditLimit) AS total_credit_limit
    FROM customers c
    LEFT JOIN employees e
    ON c.salesRepEmployeeNumber = e.employeeNumber
    WHERE c.salesRepEmployeeNumber IS NOT NULL
    GROUP BY c.salesRepEmployeeNumber, e.firstName, e.lastName
), Top_rank as(
    SELECT 
     DENSE_RANK() OVER (order by total_customers DESC) as ranking,
     sales_rep,
     total_customers,
     total_credit_limit FROM Rank_emp
) SELECT * FROM Top_rank 
WHERE ranking<=5;



-- Which sales rep has customers in the most countries?

WITH emp_country_count AS(
   SELECT 
    salesRepEmployeeNumber as empn,
    COALESCE(
            Concat(e.firstName, ' ', e.lastName),
            'Unassigned'
        ) as sales_rep,
    COUNT(distinct country) as country_count
    FROM customers c
    join employees e
    ON c.salesRepEmployeeNumber = e.employeeNumber
    GROUP BY c.salesRepEmployeeNumber, e.firstName, e.lastName 
    
  ), top_rank AS(
    SELECT 
        DENSE_RANK() OVER (ORDER BY country_count DESC) as ranking,
        empn,
        sales_rep,
        country_count
        FROM emp_country_count
  ) SELECT * FROM top_rank 
  WHERE ranking<=5 ORDER BY ranking;
    

-- How many sales reps work in each country?

SELECT 
    country,
    COUNT(distinct salesRepEmployeeNumber) as count_sren
    FROM customers
    GROUP BY country 
    ORDER BY count_sren DESC;


