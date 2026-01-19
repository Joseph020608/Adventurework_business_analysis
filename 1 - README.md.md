# AdventureWorks business analysis

## Project background
In this project I acted as a data analyst for a fictional company, upper management wants to understand the overall business performance and identify key areas of improvement.

**Goal:** Provide a comprehensive overview of sales performance, analyze customer behavior, identify the most profitable product categories and subcategories and perform Year-to-Year comparisons to support data-driven decision making.

## Dataset

The data used for this analysis comes from the **"Adventureworks Dataset for Data Analysis"** available on Kaggle, it contains sales data from **2020 to 2022** and include:
* **Demographics:** Gender, marital status, income, birth date.
* **Products:** Price, cost, description, category, subcategory.
* **Sales:** Order quantity, order number, revenue and order date.

Each row in the sales data represents a **product line within an order**

## Tools used

* **MySQL:** For data cleaning, data type casting and exploratory data analysis
* **Power BI:** For data visualization and dashboard creation
* **SQL skills:** GROUP BY, CASE WHEN (Segmentation), Aggregations (SUM, AVG, COUNT) and data cleaning (NULL handling)

## Data modeling

The analysis follows a star schema approach:

* **Fact tables:** fact_sales_2020_clean, fact_sales_2021_clean, fact_sales_2022_clean
* **Views:** vw_sales_all_clean, dim_product_clean, vw_sales_profit, vw_customer_sales_profit

Sales data was cleaned and standardized before being unified into analytical views used for business insights.

## Key insights (SQL)

* **Bikes supremacy:** Bikes is the most important product category generating approximately **23M of revenue**  and  **9M in profit**, it is followed by Accessories with **9M in revenue**  and **5M in profit** and Clothing with **365K in revenue**  and **161K in profit**

* **Product availability:** Bikes was the only category consistently available during the first six months of both 2021 and 2022. During this period, Bikes showed a profit growth of approximately **$2M**, representing a **177% increase**, highlighting its strategic importance.

* **Customers behavior:** Sales are widely distributed across the customer base, indicating **low dependency on small group of customers** and a diversified revenue structure.

## Customer segmentation

1. Customers were segmented into four groups based on total profit and profit margin using global averages as thresholds (margin% = profit/revenue):

    * **High value - High Margin:** Profit > Average profit and margin % > average margin %
    * **High value - low Margin:** Profit > Average profit and margin % < average margin %
    * **low value - High Margin:** Profit < Average profit and margin % > average margin %
    * **low value - low Margin:** Profit < Average profit and margin % < average margin %

## Dashboard (Power BI)
##### Screenshots available in /Visuals

* **Page 1:** Executive overview (KPIs + revenue/profit trend + category/subcategory)

* **Page 2:** Product and category performance (profit, margin, units, scatter)

* **Page 3:** Customer performance (distribution of customer profit + top customers + demographics)

## Recommendations

* Implement cross-sell and up-sell strategies around the Bikes category, such as offering discounted accessories (helmets, knee pads, elbow pads) when a customer purchases a bike

* Review pricing and discount strategies for the **High value - low margin** segment to improve margins without significantly impacting revenue.

* Increase Clothing sales by offering bundled discounts or complete outfit packages when customers purchase a bike.

## Limitations

* Dataset goes from 2020 to 2022, but 2022 is partial (Jan - Jun 2022)

* During the first half of 2020, Bikes was the only product category available, limiting precise comparisons with other categories.

## How to run

*   Create database
*   Import tables using the **Table data import wizard**
*   Run **analysis_structure.sql**
*   Run **key_insights.sql**