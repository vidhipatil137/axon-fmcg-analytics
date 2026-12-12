# P1457 FMCG Analytics | CEO Dashboard in Excel, Tableau, MySQL and Power BI

**Author: Vidhi Nitin Patil**

An end-to-end data analytics project on FMCG sales data. The same CEO dashboard was built in **Excel, Tableau and Power BI**, and every number was verified with **MySQL**.

---

## Business Problem

A FMCG company needs one clear view of its sales performance. The CEO wants to know how much the company sold, how fast it is growing, how profitable it is, and which channels, categories, products and stores drive the sales.

This project turns raw sales data into a clean dataset and a CEO dashboard, and proves the numbers are correct by checking them in four tools.

---

## Dataset

| Item | Detail |
|---|---|
| Source file | `FMCG_Data.xlsx` (9 sheets) |
| Tables | Sales, Products, Stores, Customers, Promotions, Suppliers, Sales Reps, Inventory, Deliveries |
| Clean sales rows | **27,971** (after removing duplicates) |
| Period | 2023 and 2024 (focus year: 2024) |
| KPIs calculated | 13 |

---

## Tools Used

| Tool | Used for |
|---|---|
| Excel | Data cleaning, lookups, KPI sheet, PivotTables, PivotCharts, slicers, dashboard |
| Tableau Public | Interactive CEO dashboard |
| MySQL | Deduplication and verification of every KPI |
| Power BI | Power Query cleaning, data model, DAX measures, CEO dashboard |

---

## Key KPIs (2024)

| KPI | Value |
|---|---|
| Total Sales | Rs 12.53 L |
| Sales Growth (YoY) | 14.24 % |
| Gross Profit | Rs 2.08 L |
| Gross Margin | 18.67 % |
| Net Quantity Sold | 15,440 units |
| Return Rate | 1.15 % |

These values match across Excel, Tableau, Power BI and SQL.

---

## Key Insights

- Sales grew **14.24 %** to **Rs 12.53 L** in 2024, compared to Rs 10.97 L in 2023.
- **Dairy** is the top category by revenue.
- **Surf Excel Matic Front Load (1kg)** is the top product.
- **MegaMart Central** is the top store.
- Gross margin is healthy at **18.67 %** and the return rate is low at **1.15 %**.

---

## Project Workflow

Raw data (9 sheets) → Excel (clean, KPIs, pivots, dashboard) → Tableau (CEO dashboard) → MySQL (verify every number) → Power BI (data model, DAX, CEO dashboard)

---

## 1. Excel Dashboard

- Converted all 9 sheets into Excel Tables
- Cleaned dates, removed duplicates and fixed category names
- Added lookup columns using XLOOKUP
- Built a KPI sheet with 13 KPIs matched to targets
- Created 5 PivotTables and 5 PivotCharts: monthly trend, channel, category, top products and top stores
- Added Channel and Category slicers
- Designed the dashboard in a navy, blue, orange and teal theme

![Excel Dashboard](screenshots/excel_dashboard.png)

---

## 2. Tableau Dashboard

- Used Tableau Public with a cleaned data file
- Built 6 KPI cards: Sales, Growth %, Gross Profit, Gross Margin, Net Quantity and Return Rate
- Charts: monthly sales trend, channel contribution, top 10 products, top 10 categories and top 10 stores
- Added Channel and Category filters
- Dark theme CEO dashboard

![Tableau Dashboard](screenshots/tableau_dashboard.png)

---

## 3. SQL Verification (MySQL)

Every number on the dashboards was verified with SQL.

- Created a clean table `sales_clean` using `SELECT DISTINCT`
- Checked duplicates, NULL values, date range and return flags
- Verified all 6 KPIs for 2024 and the YoY growth
- Verified monthly trend, channel contribution, and top 10 products, categories and stores
- Final reconciliation query compares dashboard values with SQL values

SQL concepts used: `JOIN`, `GROUP BY`, `CASE WHEN`, window function `SUM() OVER ()`, `HAVING`, `UNION ALL`, `ROUND`, `YEAR`, `MONTH`

**KPI check**

![SQL KPI Check](screenshots/sql_kpi_check.png)

**Top 10 products**

![SQL Top 10 Products](screenshots/sql_top10_products.png)

---

## 4. Power BI Dashboard

- Loaded the raw data and cleaned it in Power Query (removed duplicates on `sale_id`, fixed mixed date formats)
- Built a data model with relationships and a Date table
- Wrote DAX measures for Sales, Gross Profit, Margin, Net Quantity, Return Rate and YoY growth
- One-page CEO dashboard with 4 slicers, 6 KPI cards, a line chart, channel and category visuals, and top 10 products and stores
- Light and dark orange theme

![Power BI Dashboard](screenshots/powerbi_dashboard.png)

---

## Skills Demonstrated

Data cleaning, data modelling, KPI design, PivotTables, DAX, Power Query, SQL analysis, dashboard design, data validation and business storytelling.
