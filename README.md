# axon-fmcg-analytics
Axon FMCG sales analytics: Excel and Tableau dashboards with SQL verification
# Axon FMCG Analytics

Sales analytics project on 2 years of FMCG data (2023-2024). Part of the ExcelR capstone (P1457, Group 5). I built the dashboards in Excel and Tableau and checked every number with SQL.

## Dashboards

**Tableau CEO Dashboard**

![Tableau CEO Dashboard](images/tableau_ceo_dashboard.png)

**Excel CEO Dashboard**

![Excel CEO Dashboard](images/excel_dashboard.png)

## What the dashboard shows (focus year 2024)

- Total Sales Revenue: Rs 12.53 L
- Sales Growth vs 2023: 14.24%
- Gross Profit: Rs 2.08 L
- Gross Margin: 18.67%
- Net Quantity Sold: 15,440
- Return Rate: 1.15%

Charts: monthly sales trend (2023 vs 2024), channel contribution, top 10 products, top 10 categories and top 10 stores. Channel and Category filters work on the whole dashboard.

## Data

- 28,019 sales lines, 110 products, 20 stores, 2023-2024
- Cleaning done before analysis:
  - 48 duplicate sales rows removed (27,971 rows remain)
  - Some dates were stored as text (dd-mm-yyyy), converted to proper dates
  - Category column had 3 dirty values (" Beverages", "Snacks ", "dairy"), cleaned
- The dataset was provided by ExcelR, so it is not included in this repository.

## KPI formulas

- Total Sales Revenue = SUM(total_amount)
- Gross Margin % = Profit / (total_amount - gst_amount)
- Net Quantity = Sales quantity - Returned quantity
- Return Rate = Return rows / Total rows

## SQL verification

Data was loaded into MySQL and every KPI and chart value in Tableau was checked against SQL queries (totals, yearly sales, channel share, top 10 products, categories and stores). Example:

SELECT ROUND(SUM(total_amount), 2) FROM sales_clean WHERE YEAR(sale_date) = 2024;

## Folders

- `tableau/` Tableau workbook
- `sql/` load script and verification queries
- `images/` dashboard screenshots

## Tools

Excel, SQL (MySQL), Tableau Public. Power BI coming soon.

## Status

CEO Dashboard is complete in Excel and Tableau. Supply Chain dashboard and Power BI version are in progress.
