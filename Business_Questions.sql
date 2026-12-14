-- =====================================================================
-- E-Commerce Sales Analysis (MySQL 8)
-- Tables: Customers, Products, Orders, OrderDetails
-- =====================================================================

-- 1. Top 3 cities with the highest number of customers (key markets for marketing and logistics).
SELECT location,
       COUNT(customer_id) AS number_of_customers
FROM Customers
GROUP BY location
ORDER BY number_of_customers DESC
LIMIT 3;


-- 2. How many customers placed 1 order, 2 orders, 3 orders, and so on.
WITH Counting AS (
    SELECT customer_id,
           COUNT(order_id) AS NumberOfOrders
    FROM Orders
    GROUP BY customer_id
)
SELECT NumberOfOrders,
       COUNT(customer_id) AS CustomerCount
FROM Counting
GROUP BY NumberOfOrders
ORDER BY NumberOfOrders ASC;


-- 3. Products with an average purchase quantity of 2 per order but high total revenue (premium products).
SELECT product_id,
       AVG(quantity)                  AS AvgQuantity,
       SUM(quantity * price_per_unit) AS TotalRevenue
FROM OrderDetails
GROUP BY product_id
HAVING AVG(quantity) = 2
ORDER BY TotalRevenue DESC;


-- 4. Unique customers per product category (which categories have the widest appeal).
SELECT p.category,
       COUNT(DISTINCT o.customer_id) AS UniqueCustomers
FROM Products p
JOIN OrderDetails od ON p.product_id = od.product_id
JOIN Orders o        ON od.order_id  = o.order_id
GROUP BY p.category
ORDER BY UniqueCustomers DESC;


-- 5. Month-on-month % change in total sales.
WITH MonthlySales AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS Month,
           SUM(total_amount)                AS TotalSales
    FROM Orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT Month,
       TotalSales,
       ROUND((TotalSales - LAG(TotalSales) OVER (ORDER BY Month)) * 100
             / LAG(TotalSales) OVER (ORDER BY Month), 2) AS PercentChange
FROM MonthlySales
ORDER BY Month;


-- 6. Month-on-month change in average order value.
WITH MonthlyAOV AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS Month,
           ROUND(AVG(total_amount), 2)      AS AvgOrderValue
    FROM Orders
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT Month,
       AvgOrderValue,
       ROUND(AvgOrderValue - LAG(AvgOrderValue) OVER (ORDER BY Month), 2) AS ChangeInValue
FROM MonthlyAOV
ORDER BY ChangeInValue DESC;


-- 7. Products with the fastest turnover (sold most often).
SELECT product_id,
       COUNT(DISTINCT order_id) AS SalesFrequency
FROM OrderDetails
GROUP BY product_id
ORDER BY SalesFrequency DESC
LIMIT 5;


-- 8. Products bought by less than 40% of the customer base.
WITH TotalCustomers AS (
    SELECT COUNT(*) AS total_customers
    FROM Customers
),
ProductReach AS (
    SELECT p.product_id,
           p.name,
           COUNT(DISTINCT o.customer_id) AS UniqueCustomerCount
    FROM Products p
    LEFT JOIN OrderDetails od ON p.product_id = od.product_id
    LEFT JOIN Orders o        ON od.order_id  = o.order_id
    GROUP BY p.product_id, p.name
)
SELECT pr.product_id,
       pr.name,
       pr.UniqueCustomerCount
FROM ProductReach pr
CROSS JOIN TotalCustomers tc
WHERE pr.UniqueCustomerCount < tc.total_customers * 0.40
ORDER BY pr.UniqueCustomerCount;


-- 9. Month-on-month growth in the customer base (new customers by month of first purchase).
WITH FirstPurchase AS (
    SELECT customer_id,
           MIN(order_date) AS first_purchase
    FROM Orders
    GROUP BY customer_id
),
NewByMonth AS (
    SELECT DATE_FORMAT(first_purchase, '%Y-%m') AS FirstPurchaseMonth,
           COUNT(customer_id)                   AS TotalNewCustomers
    FROM FirstPurchase
    GROUP BY DATE_FORMAT(first_purchase, '%Y-%m')
)
SELECT FirstPurchaseMonth,
       TotalNewCustomers,
       ROUND((TotalNewCustomers - LAG(TotalNewCustomers) OVER (ORDER BY FirstPurchaseMonth)) * 100
             / LAG(TotalNewCustomers) OVER (ORDER BY FirstPurchaseMonth), 2) AS NewCustomerGrowthPct
FROM NewByMonth
ORDER BY FirstPurchaseMonth;


-- 10. Top 3 months by sales (peak demand for stock, marketing and staffing).
SELECT DATE_FORMAT(order_date, '%Y-%m') AS Month,
       SUM(total_amount)                AS TotalSales
FROM Orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY TotalSales DESC
LIMIT 3;
