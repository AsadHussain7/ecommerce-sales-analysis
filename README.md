# E-commerce Sales Analysis (MySQL, Power BI & Excel)

Analysis of 34,500 e-commerce orders (Sep 2023 - Sep 2025) using MySQL.
Dataset: Kaggle e-commerce sales dataset.

## What I did
- Data checks: duplicates, NULLs, date range, distinct values
- Safe data handling: backup table, transaction with ROLLBACK
- Database design: PRIMARY KEY, FOREIGN KEY, lookup table, INNER JOIN
- Analysis: sales and profit, returns, customers, time trends
- Advanced: LEFT/RIGHT JOIN, UNION ALL, ROLLUP, subquery, views for Power BI

## Key findings
- Total sales: 5.87M, average order value: 170.01
- South is the top region (1.30M); Electronics is 3.32M of sales
- Grocery has a negative average profit per order (-2.26)
- 1,903 orders were returned; Online orders account for 1,691 of them
- December 2024 is the best month (278,154)

## Skills
MySQL: GROUP BY/HAVING, CASE WHEN, JOINs, UNION ALL, ROLLUP, subqueries, views, transactions, PK/FK

## File
ecommerce_sales_analysis.sql


## Power BI Dashboard
Built a 3-page interactive dashboard on the same ecommerce data (exported from MySQL).

![Overview](Power%20BI/01_overview.png)
![Detail View](Power%20BI/02_detail_view.png)
![AI Insights](Power%20BI/03_ai_insights.png)

## Dashboard Pages
- Overview: KPI cards, slicers (Year, Region, Category), sales by region and category, returns by payment method, monthly sales trend
- Detail View: profit by category, delivery days by region, average order value by category, returns (Online vs COD), return rate by month and payment method
- AI Insights: daily sales with anomaly detection, decomposition tree, key influencers for returns

## Power BI Findings
- Total sales 5.87M from 34,500 orders; average order value 170.01
- Return rate is 5.52%; 89% of returned orders are Online payments (1,691 of 1,903)
- Average delivery time is 4.81 days
- Fashion orders are about 1.8x more likely to be returned than average (key influencers)

## Note
Data runs 12 Sep 2023 - 11 Sep 2025. The first and last Septembers are partial, so the September dip in the monthly trend is not a real decline.

## Power BI Skills
Power Query (cleaning), data modeling (one-to-many relationship), DAX (SUM, DISTINCTCOUNT, DIVIDE, CALCULATE, AVERAGE), slicers, page navigation buttons, decomposition tree, key influencers, anomaly detection

## Power BI Files
Power BI folder: .pbix file and screenshots


## Excel Analysis

Built an Excel dashboard on the same dataset (34,500 orders).

- Loaded data with Power Query; helper columns: Year, Month, Return Status, Payment Type (XLOOKUP)
- KPIs using SUM, COUNTA, COUNTIF, SUMIFS
- 4 PivotTables (Region, Category, Month x Year, Returns by Payment Type) with conditional formatting
- Pivot charts and 4 slicers (Region, Category, Year, Payment Type)
- Key Insights sheet

**Key results:** Total Sales 5.87M | AOV 170.01 | Return rate 5.52% | Top region: South (1.30M) | Top category: Electronics (3.32M) | Best month: Dec 2024

Note: Sep 2023 and Sep 2025 are partial months. KPI cards are static (they do not change with slicers).

![Excel Dashboard](Excel%20Project/01_dashboard.png)
![Pivot Tables](Excel%20Project/02_pivots.png)
![Key Insights](Excel%20Project/03_insights.png)

File: `Excel Project/ecommerce_excel_analysis_v2.xlsx`
