-- Category performance / Calculate total revenue, total profit and margin % per category 

SELECT CategoryName,
	SUM(revenue) AS TotalRevenue,
    SUM(cost) AS TotalCosts,
    SUM(profit) AS TotalProfit,
    ROUND(COALESCE((SUM(profit)/NULLIF(SUM(revenue), 0)*100), 0), 2) AS margin_perc
FROM vw_sales_profit
GROUP BY categoryname
ORDER BY TotalProfit DESC;

-- 2020 performance

SELECT CategoryName,
	SUM(revenue) AS revenue,
    SUM(profit) AS profit
FROM vw_sales_profit
WHERE OrderDate BETWEEN '2020-01-01' AND '2020-12-31'
GROUP BY CategoryName;

-- Top 10 per subcategory / Calculate total revenue, total profit and margin % per subcategory 

SELECT SubcategoryName,
	SUM(revenue) AS TotalRevenue,
    SUM(cost) AS TotalCosts,
    SUM(profit) AS TotalProfit,
    ROUND(COALESCE((SUM(profit)/NULLIF(SUM(revenue), 0)*100), 0), 2) AS margin_perc,
    SUM(OrderQuantity) AS UnitsSold
FROM vw_sales_profit
GROUP BY Subcategoryname
ORDER BY TotalRevenue DESC
LIMIT 10;

-- YTD YoY(2021 vs 2022) / Revenue, profit and margin comparison 2021 VS 2022 per category

SELECT 
	Categoryname,
	SUM(CASE WHEN YEAR(OrderDate)=2021 THEN Revenue ELSE 0 END) AS revenue_2021_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END) AS profit_2021_YTD,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END)/NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2021 THEN Revenue ELSE 0 END), 0)), 2) AS margin_2021_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2022 THEN revenue ELSE 0 END) AS revenue_2022_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) AS profit_2022_YTD,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END)/NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2022 THEN Revenue ELSE 0 END), 0)), 2) AS margin_2022_YTD,
    (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) - SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END)) AS profit_growth,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) - SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END))/
    NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END), 0), 2) AS profit_growth_pct
FROM vw_sales_profit
WHERE (OrderDate BETWEEN '2021-01-01' AND '2021-06-30')
	OR (OrderDate BETWEEN '2022-01-01' AND '2022-06-30')
GROUP BY categoryname
HAVING revenue_2021_YTD >0 AND revenue_2022_YTD > 0 ;

-- YTD YoY (2021 vs 2022) / Revenue, profit and margin comparison 2021 VS 2022 per Subcategory
    
SELECT 
	SubCategoryname,
	SUM(CASE WHEN YEAR(OrderDate)=2021 THEN Revenue ELSE 0 END) AS revenue_2021_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END) AS profit_2021_YTD,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END)/NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2021 THEN Revenue ELSE 0 END), 0)), 2) AS margin_2021_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2022 THEN revenue ELSE 0 END) AS revenue_2022_YTD,
    SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) AS profit_2022_YTD,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END)/NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2022 THEN Revenue ELSE 0 END), 0)), 2) AS margin_2022_YTD,
    (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) - SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END)) AS profith_growth,
    ROUND(100 * (SUM(CASE WHEN YEAR(OrderDate)=2022 THEN profit ELSE 0 END) - SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END))/
    NULLIF(SUM(CASE WHEN YEAR(OrderDate)=2021 THEN profit ELSE 0 END), 0), 2) AS profith_growth_perc
FROM vw_sales_profit
WHERE (OrderDate BETWEEN '2021-01-01' AND '2021-06-30')
	OR (OrderDate BETWEEN '2022-01-01' AND '2022-06-30')
GROUP BY Subcategoryname
HAVING revenue_2021_YTD > 0 AND revenue_2022_YTD > 0;

-- Rank customers per profit and cumulative share

SELECT
	t.*,
    RANK() OVER(ORDER BY t.profit DESC) AS Ranking,
    SUM(t.share) OVER (ORDER BY t.profit DESC) AS cumulativeShare
FROM (SELECT 
	CR.CustomerKey,
    CR.FirstName,
    CR.LastName,
    SUM(SP.profit) AS profit,
    SUM(SP.revenue) AS revenue,
    SUM(SP.OrderQuantity) AS Orderquantity,
    ROUND((SUM(SP.profit)/(SELECT SUM(profit) FROM vw_sales_profit)* 100), 2) AS Share
FROM customers_raw AS CR
JOIN vw_sales_profit AS SP
	ON CR.CustomerKey = SP.CustomerKey
GROUP BY CR.CustomerKey, CR.FirstName, CR.LastName
ORDER BY profit DESC) AS t;

-- Customer profitability table

SELECT
	CustomerKey,
    COUNT(DISTINCT OrderNumber) AS OrderCount,
    SUM(OrderQuantity) AS Units,
    SUM(revenue) AS revenue,
    SUM(profit) AS profit,
    (SUM(profit) / NULLIF(SUM(revenue), 0))*100 AS margin_perc
FROM vw_customer_sales_profit
GROUP BY CustomerKey
ORDER BY profit DESC;

-- Value segmentation total (per segment)

SELECT value_segment,
	COUNT(*) AS customers,
    SUM(profit) AS total_profit,
    SUM(revenue) AS total_revenue
FROM(
	WITH customer_kpi AS(
		SELECT
		CustomerKey,
		SUM(revenue) AS revenue,
		SUM(profit) AS profit,
		(SUM(profit) / NULLIF(SUM(revenue), 0)* 100) as margin_perc
	FROM vw_customer_sales_profit
	GROUP BY CustomerKey
),

	benchmarks AS (
		SELECT
		AVG(profit) AS avg_profit,
		AVG(margin_perc) AS avg_margin_perc
	FROM customer_kpi
)

	SELECT CK.CustomerKey,
		CK.revenue,
		CK.profit,
		CK.margin_perc,
		CASE
			WHEN CK.profit >= BK.avg_profit AND CK.margin_perc >= BK.avg_margin_perc THEN 'High value - High Margin'
			WHEN CK.profit >= BK.avg_profit AND CK.margin_perc <= BK.avg_margin_perc THEN 'High value - Low Margin' 
			WHEN CK.profit <= BK.avg_profit AND CK.margin_perc >= BK.avg_margin_perc THEN 'Low value - High Margin'
			WHEN CK.profit <= BK.avg_profit AND CK.margin_perc <= BK.avg_margin_perc THEN 'Low value - Low Margin'
			ELSE 'Non applies'
		END AS Value_segment
	FROM customer_kpi AS CK
	CROSS JOIN benchmarks AS BK
) AS t
GROUP BY value_segment
ORDER BY total_profit DESC;