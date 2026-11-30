USE logistics_analytics;

-- Verifying the Total_rows_loaded
SELECT 'customers' AS tbl, COUNT(*) AS rows_loaded FROM dbo.customers
UNION ALL SELECT 'warehouse', COUNT(*) FROM dbo.warehouse
UNION ALL SELECT 'carriers', COUNT(*) FROM dbo.carriers
UNION ALL SELECT 'shipments', COUNT(*) FROM dbo.shipments;

-- Verifying the null value
SELECT COUNT(*) AS null_delivery_dates
FROM dbo.shipments
WHERE Delivery_Date IS NULL;



-- Customer with Highest Number of Shipments

SELECT TOP 5
    c.Customer_ID,
    c.Customer_Name,
    c.Loyalty_Tier,
    COUNT(s.Shipment_ID) AS Total_Shipments
FROM dbo.shipments s
JOIN dbo.customers c ON s.Customer_ID = c.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name, c.Loyalty_Tier
ORDER BY Total_Shipments DESC, c.Customer_ID ASC;


-- Carriers with > 500 Shipments & Avg Delivery Delay

-- Strict threshold (> 500)
SELECT
    c.Carrier_ID,
    c.Carrier_Name,
    COUNT(s.Shipment_ID) AS Total_Shipments,
    ROUND(AVG(CAST(DATEDIFF(DAY, s.Dispatch_Date, s.Delivery_Date) AS FLOAT)), 2) AS Avg_Delivery_Days
FROM dbo.shipments s
JOIN dbo.carriers c ON s.Carrier_ID = c.Carrier_ID
GROUP BY c.Carrier_ID, c.Carrier_Name
HAVING COUNT(s.Shipment_ID) > 500
ORDER BY Total_Shipments DESC;

-- Follow-up: Top 5 highest-volume carriers (since max is 445)
SELECT TOP 5
    c.Carrier_ID,
    c.Carrier_Name,
    COUNT(s.Shipment_ID) AS Total_Shipments,
    ROUND(AVG(CAST(DATEDIFF(DAY, s.Dispatch_Date, s.Delivery_Date) AS FLOAT)), 2) AS Avg_Delivery_Days
FROM dbo.shipments s
JOIN dbo.carriers c ON s.Carrier_ID = c.Carrier_ID
GROUP BY c.Carrier_ID, c.Carrier_Name
ORDER BY Total_Shipments DESC;

-- Warehouse with Highest Number of Delayed Shipments

SELECT TOP 5
    w.Warehouse_ID,
    w.Warehouse_Name,
    w.Region,
    COUNT(s.Shipment_ID) AS Delayed_Shipments
FROM dbo.shipments s
JOIN dbo.warehouse w ON s.Warehouse_ID = w.Warehouse_ID
WHERE s.Delivery_Status = 'Delayed'
GROUP BY w.Warehouse_ID, w.Warehouse_Name, w.Region
ORDER BY Delayed_Shipments DESC, w.Warehouse_ID ASC;

-- Return Rate Across Delivery Modes

SELECT
    Delivery_Mode,
    COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Is_Returned = 1 THEN 1 ELSE 0 END) AS Returned_Shipments,
    ROUND(100.0 * SUM(CASE WHEN Is_Returned = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS Return_Rate_Pct
FROM dbo.shipments
GROUP BY Delivery_Mode
ORDER BY Return_Rate_Pct DESC;

-- Total Shipping Cost & Average Weight by Region

SELECT
    w.Region,
    ROUND(SUM(s.Cost_Incurred), 2) AS Total_Shipping_Cost,
    ROUND(AVG(s.Product_Weight_kg), 2) AS Avg_Weight_kg
FROM dbo.shipments s
JOIN dbo.warehouse w ON s.Warehouse_ID = w.Warehouse_ID
GROUP BY w.Region
ORDER BY Total_Shipping_Cost DESC;

-- Top 3 Delivered Shipments with Longest Delivery Delays

SELECT TOP 3
    Shipment_ID,
    Customer_ID,
    Carrier_ID,
    DATEDIFF(DAY, Dispatch_Date, Delivery_Date) AS Delivery_Days,
    Cost_Incurred
FROM dbo.shipments
WHERE Delivery_Status = 'Delivered'
ORDER BY Delivery_Days DESC, Cost_Incurred DESC;

--  Each Customer's First Shipment Date
SELECT
    c.Customer_ID,
    c.Customer_Name,
    MIN(s.Order_Date) AS First_Order_Date
FROM dbo.customers c
INNER JOIN dbo.shipments s ON c.Customer_ID = s.Customer_ID
GROUP BY c.Customer_ID, c.Customer_Name
ORDER BY First_Order_Date ASC;


-- Warehouse Ranking by Total Shipping Costs
WITH wh_costs AS (
    SELECT
        w.Warehouse_ID,
        w.Warehouse_Name,
        w.Region,
        ROUND(SUM(s.Cost_Incurred), 2) AS Total_Cost
    FROM dbo.shipments s
    JOIN dbo.warehouse w ON s.Warehouse_ID = w.Warehouse_ID
    GROUP BY w.Warehouse_ID, w.Warehouse_Name, w.Region
)
SELECT
    DENSE_RANK() OVER (ORDER BY Total_Cost DESC) AS Cost_Rank,
    Warehouse_ID,
    Warehouse_Name,
    Region,
    Total_Cost
FROM wh_costs
ORDER BY Cost_Rank;

-- Shipment with Highest Cost per Kilometer
SELECT TOP 5
    Shipment_ID,
    Carrier_ID,
    Delivery_Mode,
    Delivery_Distance_km,
    Product_Weight_kg,
    Cost_Incurred,
    ROUND(Cost_Incurred / Delivery_Distance_km, 4) AS Cost_per_km
FROM dbo.shipments
ORDER BY Cost_per_km DESC;

-- City with Highest Number of Returned Shipments

SELECT TOP 5
    Customer_City,
    COUNT(*) AS Returned_Shipments
FROM dbo.shipments
WHERE Is_Returned = 1
GROUP BY Customer_City
ORDER BY Returned_Shipments DESC, Customer_City ASC;

-- Customers Receiving Shipments in Their Registered City
SELECT
    s.Shipment_ID,
    c.Customer_ID,
    c.Customer_Name,
    c.City AS Registered_City,
    s.Customer_City AS Delivery_City
FROM dbo.shipments s
JOIN dbo.customers c ON s.Customer_ID = c.Customer_ID
WHERE LOWER(LTRIM(RTRIM(s.Customer_City))) = LOWER(LTRIM(RTRIM(c.City)));
-- Result: 0 rows.
-- Analytical Note: Customers.City (1,846 unique) and Shipments.Customer_City (7,739 unique)
-- have zero customer-level matches, indicating a synthetic data-generation artifact
-- (in production, this would trigger an ETL/address-mapping audit).

-- Last 6 Months Trend (Anchored to 2025-07-31)
SELECT
    CONVERT(VARCHAR(7), Order_Date, 120) AS Order_Month,
    COUNT(*) AS Total_Shipments,
    SUM(CASE WHEN Is_Returned = 1 THEN 1 ELSE 0 END) AS Returns,
    SUM(CASE WHEN Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Count,
    SUM(CASE WHEN Delivery_Status = 'Cancelled' THEN 1 ELSE 0 END) AS Cancelled_Count
FROM dbo.shipments
WHERE Order_Date >= '2025-02-01' AND Order_Date <= '2025-07-31'
GROUP BY CONVERT(VARCHAR(7), Order_Date, 120)
ORDER BY Order_Month;

-- Air-Specialist Carriers with Return Rate < 5%
WITH air_carriers AS (
    SELECT
        c.Carrier_ID,
        c.Carrier_Name,
        COUNT(s.Shipment_ID) AS Total_Shipments,
        SUM(CASE WHEN s.Is_Returned = 1 THEN 1 ELSE 0 END) AS Returns,
        ROUND(100.0 * SUM(CASE WHEN s.Is_Returned = 1 THEN 1 ELSE 0 END) / COUNT(s.Shipment_ID), 2) AS Return_Rate_Pct
    FROM dbo.shipments s
    JOIN dbo.carriers c ON s.Carrier_ID = c.Carrier_ID
    WHERE c.Mode_Speciality = 'Air'
    GROUP BY c.Carrier_ID, c.Carrier_Name
)
-- Strict threshold (< 5%)
SELECT * FROM air_carriers
WHERE Return_Rate_Pct < 5.00
ORDER BY Return_Rate_Pct ASC;

-- Result: 0 rows meet the < 5% return-rate SLA (actual range: 7.94% - 12.01%).
-- Follow-up below ranks all 9 Air-specialist carriers to identify the best available partners (CR003 & CR018).