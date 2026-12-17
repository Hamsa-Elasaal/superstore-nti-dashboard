/****************************************************************************************
 PROJECT: SALES ANALYSIS
 DATASETS: orders_clean, returns_clean
 PURPOSE: Organized SQL queries aligned with the Power BI dashboards
 ENGINE: written in T-SQL for SQL Server
****************************************************************************************/

----------------------------------------------------------------------------------------
-- BASE DATA (FACT TABLE)
----------------------------------------------------------------------------------------
SELECT * 
FROM orders_clean;

----------------------------------------------------------------------------------------
-- DASHBOARD 1: EXECUTIVE OVERVIEW
-- High-level KPIs for Top Management
----------------------------------------------------------------------------------------

-- Total Sales & Total Profit by Region
SELECT 
    Region,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales,
    CONCAT(
        CAST(ROUND(SUM(Profit) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Profit
FROM orders_clean
GROUP BY Region
ORDER BY Total_Sales DESC;

-- Total Orders by Region
SELECT 
    Region,
    COUNT(DISTINCT Order_ID) AS Total_Orders
FROM orders_clean
GROUP BY Region
ORDER BY Total_Orders DESC;

-- Profit Ratio (%) by Region
SELECT
    Region,
    ROUND(
        (SUM(Profit) / NULLIF(SUM(Sales),0)) * 100,
        2
    ) AS Profit_Ratio_Percent
FROM orders_clean
GROUP BY Region
ORDER BY Profit_Ratio_Percent DESC;

-- Return Rate (%) by Region
SELECT
    o.Region,
    FORMAT(
        ROUND(
            COUNT(r.Order_ID) * 100.0 / COUNT(o.Order_ID),
            2
        ),
        'N2'
    ) + '%' AS Return_Rate_Percent
FROM orders_clean o
LEFT JOIN returns_clean r
    ON o.Order_ID = r.Order_ID
GROUP BY o.Region
ORDER BY
    ROUND(COUNT(r.Order_ID) * 100.0 / COUNT(o.Order_ID), 2) DESC;

----------------------------------------------------------------------------------------
-- DASHBOARD 2: STRATEGIC PERFORMANCE
-- Trends, Regions & Categories
----------------------------------------------------------------------------------------

-- Sales Trend Over Time
SELECT
    YEAR(Order_Date) AS Order_Year,
    MONTH(Order_Date) AS Order_Month,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales
FROM orders_clean
GROUP BY YEAR(Order_Date), MONTH(Order_Date)
ORDER BY Order_Year, Order_Month;

-- Profit by State
SELECT
    State,
    CONCAT(
        CAST(ROUND(SUM(Profit) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Profit
FROM orders_clean
GROUP BY State
ORDER BY SUM(Profit) DESC;

-- Sales by State
SELECT
    State,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales
FROM orders_clean
GROUP BY State
ORDER BY SUM(Sales) DESC;

-- Top Categories by Sales
SELECT
    Category,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales
FROM orders_clean
GROUP BY Category
ORDER BY SUM(Sales) DESC;

-- Profit by Category
SELECT
    Category,
    CONCAT(
        CAST(ROUND(SUM(Profit) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Profit
FROM orders_clean
GROUP BY Category
ORDER BY SUM(Profit) DESC;

----------------------------------------------------------------------------------------
-- DASHBOARD 3: PRODUCT DEEP DIVE
-- Category, Sub-Category & Product Performance
----------------------------------------------------------------------------------------

-- Sub-Categories by Sales
SELECT
    Sub_Category,
    ROUND(SUM(Sales)/1000.0, 2) AS Sales_K
FROM orders_clean
GROUP BY Sub_Category
ORDER BY Sales_K DESC;

-- Sub-Categories by Profit
SELECT
    Sub_Category,
    ROUND(SUM(Profit)/1000.0, 2) AS Profit_K
FROM orders_clean
GROUP BY Sub_Category
ORDER BY Profit_K DESC;

-- Products with Negative Profit
SELECT
    Product_Name,
    ROUND(SUM(Profit)/1000.0, 2) AS Profit_K
FROM orders_clean
GROUP BY Product_Name
HAVING SUM(Profit) < 0
ORDER BY Profit_K;

----------------------------------------------------------------------------------------
-- DASHBOARD 4: CUSTOMER INSIGHTS
-- Customer Behavior & Value
----------------------------------------------------------------------------------------

-- Number of Customers 
SELECT
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM orders_clean

-- Repeat Customers
SELECT
    COUNT(*) AS Repeat_Customers
FROM (
    SELECT Customer_ID
    FROM orders_clean
    GROUP BY Customer_ID
    HAVING COUNT(DISTINCT Order_ID) > 1
) t;

-- Average Customer Lifetime Value (K)
SELECT
    ROUND(AVG(Customer_Sales)/1000.0, 2) AS Avg_CLV_K
FROM (
    SELECT
        Customer_ID,
        SUM(Sales) AS Customer_Sales
    FROM orders_clean
    GROUP BY Customer_ID
) t;

-- Top 10 Customers by Sales
SELECT TOP 10
    Customer_Name,
    ROUND(SUM(Sales)/1000.0, 2) AS Sales_K
FROM orders_clean
GROUP BY Customer_Name
ORDER BY Sales_K DESC;

-- Customer Order Frequency Distribution
SELECT
    Orders_Count,
    COUNT(*) AS Customers
FROM (
    SELECT
        Customer_ID,
        COUNT(DISTINCT Order_ID) AS Orders_Count
    FROM orders_clean
    GROUP BY Customer_ID
) t
GROUP BY Orders_Count
ORDER BY Orders_Count;

-- Discount Impact on Sales & Profit
SELECT
    Discount,
    Discount * 100 AS Discount_Percent,
    CONCAT(CAST(Discount * 100 AS INT), '%') AS Discount_Display,
    SUM(Sales) AS Sales,
    SUM(Profit) AS Profit
FROM orders_clean
GROUP BY Discount
ORDER BY Discount;

----------------------------------------------------------------------------------------
-- OPERATIONAL & SUPPORTING INSIGHTS
----------------------------------------------------------------------------------------

-- Regional Efficiency
SELECT
    Region,
    SUM(Sales) AS Sales,
    SUM(Profit) AS Profit,
    ROUND(SUM(Profit) * 100.0 / NULLIF(SUM(Sales), 0), 2) AS Margin
FROM orders_clean
GROUP BY Region;

-- Return Behavior by Category
SELECT
    Category,
    COUNT(DISTINCT r.Order_ID) AS Returned_Orders
FROM orders_clean o
JOIN returns_clean r
    ON o.Order_ID = r.Order_ID
GROUP BY Category
ORDER BY Returned_Orders DESC;

-- Customer Segmentation (RFM Analysis)
SELECT
    Customer_ID,
    COUNT(DISTINCT Order_ID) AS Frequency,
    SUM(Sales) AS Monetary,
    MAX(Order_Date) AS Last_Order_Date
FROM orders_clean
GROUP BY Customer_ID;

-- Shipping Mode vs Sales & Profit
SELECT
    Ship_Mode,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales,
    CONCAT(
        CAST(ROUND(SUM(Profit) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Profit
FROM orders_clean
GROUP BY Ship_Mode
ORDER BY SUM(Profit) DESC;

-- Loss-Making Customers
SELECT
    Customer_Name,
    CONCAT(
        CAST(ROUND(SUM(Sales) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Sales,
    CONCAT(
        CAST(ROUND(SUM(Profit) / 1000.0, 2) AS DECIMAL(10,2)),
        ' K'
    ) AS Total_Profit
FROM orders_clean
GROUP BY Customer_Name
HAVING SUM(Profit) < 0
ORDER BY SUM(Profit);
