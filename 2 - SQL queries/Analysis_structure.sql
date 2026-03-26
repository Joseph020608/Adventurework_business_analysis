-- Database creation
DROP DATABASE IF EXISTS AdventureWorks;

CREATE DATABASE AdventureWorks;

USE AdventureWorks;

-- Count checks

SELECT COUNT(customerkey) FROM customers_raw;

SELECT COUNT(*) FROM sales_2020;

SELECT COUNT(*) FROM sales_2021;

SELECT COUNT(*) FROM sales_2022;

-- Checking data types and exploratory analysis of each table

SELECT * FROM customers_raw LIMIT 30;

SELECT * FROM sales_2020 LIMIT 30;

SELECT * FROM sales_2021 LIMIT 30;

SELECT * FROM sales_2022 LIMIT 30;

-- Select unique numbers of orders per month per year

SELECT MONTH(OrderDate) AS month, COUNT(DISTINCT OrderNumber) AS num_orders
FROM sales_2020
GROUP BY month;

SELECT MONTH(OrderDate) AS month, COUNT(DISTINCT OrderNumber) AS num_orders
FROM sales_2021
GROUP BY month;

SELECT MONTH(OrderDate) AS month, COUNT(DISTINCT OrderNumber) AS num_orders
FROM sales_2022
GROUP BY month;

-- Verify each row is a product within an order

SELECT OrderNumber, COUNT(*)
FROM sales_2020
GROUP BY OrderNumber
HAVING COUNT(*) > 1
LIMIT 100;

-- Create clean sales tables with correct data types

DROP TABLE IF EXISTS fact_sales_2021_clean;

CREATE TABLE fact_sales_2021_clean (
	OrderDate DATE,
    StockDate DATE,
    OrderNumber VARCHAR(15),
    ProductKey INT,
    CustomerKey INT,
    TerritoryKey INT,
    OrderLineItem INT,
    OrderQuantity INT,
    PRIMARY KEY(OrderNumber, OrderLineItem)
);

INSERT INTO fact_sales_2021_clean (
	OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
)
SELECT
	CAST(OrderDate AS DATE),
    CAST(StockDate AS DATE),
    OrderNumber,
    CAST(ProductKey AS SIGNED),
    CAST(CustomerKey AS SIGNED),
    CAST(TerritoryKey AS SIGNED),
    CAST(OrderLineItem AS SIGNED),
    CAST(OrderQuantity AS SIGNED)
FROM sales_2021;

DROP TABLE IF EXISTS fact_sales_2020_clean;

CREATE TABLE fact_sales_2020_clean (
	OrderDate DATE,
    StockDate DATE,
    OrderNumber VARCHAR(15),
    ProductKey INT,
    CustomerKey INT,
    TerritoryKey INT,
    OrderLineItem INT,
    OrderQuantity INT,
    PRIMARY KEY(OrderNumber, OrderLineItem)
);

INSERT INTO fact_sales_2020_clean (
	OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
)
SELECT
	CAST(OrderDate AS DATE),
    CAST(StockDate AS DATE),
    OrderNumber,
    CAST(ProductKey AS SIGNED),
    CAST(CustomerKey AS SIGNED),
    CAST(TerritoryKey AS SIGNED),
    CAST(OrderLineItem AS SIGNED),
    CAST(OrderQuantity AS SIGNED)
FROM sales_2020;

-- Create view of the 3 sales clean tables

DROP TABLE IF EXISTS fact_sales_2022_clean;

CREATE TABLE fact_sales_2022_clean (
	OrderDate DATE,
    StockDate DATE,
    OrderNumber VARCHAR(15),
    ProductKey INT,
    CustomerKey INT,
    TerritoryKey INT,
    OrderLineItem INT,
    OrderQuantity INT,
    PRIMARY KEY(OrderNumber, OrderLineItem)
);

INSERT INTO fact_sales_2022_clean (
	OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
)
SELECT
	CAST(OrderDate AS DATE),
    CAST(StockDate AS DATE),
    OrderNumber,
    CAST(ProductKey AS SIGNED),
    CAST(CustomerKey AS SIGNED),
    CAST(TerritoryKey AS SIGNED),
    CAST(OrderLineItem AS SIGNED),
    CAST(OrderQuantity AS SIGNED)
FROM sales_2022;

-- Create view for the 3 sales tables

CREATE OR REPLACE VIEW vw_sales_all_clean AS 
SELECT OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
FROM fact_sales_2020_clean

UNION ALL 

SELECT
	OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
FROM fact_sales_2021_clean

UNION ALL

SELECT 
	OrderDate,
    StockDate,
    OrderNumber,
    ProductKey,
    CustomerKey,
    TerritoryKey,
    OrderLineItem,
    OrderQuantity
FROM fact_sales_2022_clean;

-- Create dim product clean with products general, product subcategory and product category tables

CREATE OR REPLACE VIEW dim_product_clean AS
SELECT
	P.ProductKey,
    P.ProductName,
    CAST(P.ProductCost AS DECIMAL(10,2)) AS ProductCost,
	CAST(P.ProductPrice AS DECIMAL(10,2)) AS ProductPrice,
    S.SubcategoryName,
    C.CategoryName
FROM products_general AS P
INNER JOIN product_subcategories AS S
	ON P.ProductSubcategoryKey = S.ProductSubcategoryKey
INNER JOIN product_categories AS C
	ON C.ProductCategoryKey = S.ProductCategoryKey;
    
-- Create unified view with sales all clean view and dim product clean view, add revenue, cost and profit columns
   
CREATE OR REPLACE VIEW vw_sales_profit AS
SELECT 
	SAC.OrderDate,
    SAC.StockDate,
    SAC.OrderNumber,
    SAC.ProductKey,
    SAC.CustomerKey,
    SAC.TerritoryKey,
    SAC.OrderLineItem,
    SAC.OrderQuantity,
    PC.ProductName,
    PC.ProductCost,
    PC.ProductPrice,
    PC.SubcategoryName,
    PC.CategoryName,
    (SAC.OrderQuantity * PC.ProductPrice) AS revenue,
    (SAC.OrderQuantity * PC.ProductCost) AS cost,
    (SAC.OrderQuantity * PC.ProductPrice) - (SAC.OrderQuantity * PC.ProductCost) AS profit
FROM vw_sales_all_clean AS SAC
INNER JOIN dim_product_clean AS PC
	ON SAC.ProductKey = PC.ProductKey;
    
-- Create dim of customer clean

DROP TABLE IF EXISTS dim_customer_clean;

CREATE TABLE dim_customer_clean (
CustomerKey INT,
FirstName VARCHAR(50),
LastName VARCHAR(50),
Gender VARCHAR(10),
MaritalStatus VARCHAR(10),
EmailAddress VARCHAR(125),
BirthDate DATE,
PRIMARY KEY(CustomerKey)
);

INSERT INTO dim_customer_clean (
	CustomerKey,
	FirstName,
	LastName,
	Gender,
	MaritalStatus,
	EmailAddress,
	BirthDate
)
SELECT 
	CAST(CustomerKey AS UNSIGNED),
    TRIM(FirstName),
    TRIM(LastName),
    CASE WHEN Gender='M' THEN 'Male' WHEN Gender='F' THEN 'Female' ELSE 'Unknown' END,
    CASE WHEN MaritalStatus='M' THEN 'Married' WHEN MaritalStatus='S' THEN 'Single' END,
    TRIM(EmailAddress),
    BirthDate
FROM customers_raw;

-- Check Dim customers is correct

SELECT COUNT(*) AS total, COUNT(DISTINCT customerkey) AS distinct_customers
FROM dim_customer_clean;

SELECT MaritalStatus, COUNT(*)
FROM dim_customer_clean
GROUP BY MaritalStatus;

SELECT COUNT(*)
FROM dim_customer_clean
WHERE EmailAddress NOT LIKE '%@%';

-- Unify Sales-profit with dim_customer_clean

CREATE OR REPLACE VIEW vw_customer_sales_profit AS 
	SELECT
		SP.OrderDate,
        SP.OrderNumber,
        SP.ProductKey,
        SP.CustomerKey,
        SP.TerritoryKey,
        SP.OrderQuantity,
        SP.ProductPrice,
        SP.SubCategoryName,
        SP.CategoryName,
        SP.revenue,
		SP.cost,
        SP.profit,
        CC.FirstName,
        CC.LastName,
        CC.Gender,
        CC.MaritalStatus,
        CC.EmailAddress,
        CC.BirthDate
	FROM vw_sales_profit AS SP
	JOIN dim_customer_clean AS CC
		ON SP.CustomerKey = CC.CustomerKey;
        
-- Check vw_customer_sales_profit is correct

SELECT COUNT(*) FROM vw_customer_sales_profit;

SELECT COUNT(DISTINCT CustomerKey) FROM vw_customer_sales_profit;

SELECT
	SUM(CustomerKey IS NULL),
    SUM(FirstName IS NULL),
    SUM(revenue IS NULL),
    SUM(profit IS NULL)
FROM vw_customer_sales_profit;

