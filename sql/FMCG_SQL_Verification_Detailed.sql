/* ==========================================================================
   PROJECT   : P1457 FMCG Analytics (ExcelR Capstone) | Group 5
   FILE      : FMCG_SQL_Verification_Detailed.sql
   PURPOSE   : Verify every dashboard number (Excel, Tableau, Power BI)
               using MySQL on the cleaned sales data.
   DATABASE  : fmcg_db
   TABLES    : sales_transactions (raw), sales_clean (deduplicated),
               products, stores
   HOW TO RUN: Run one query at a time. Click inside a query and press
               Ctrl + Enter. Compare the result with the EXPECTED line.
   ========================================================================== */

USE fmcg_db;


/* ==========================================================================
   SECTION 1 : DATA PREPARATION AND DATA QUALITY CHECKS
   ========================================================================== */

-- 1.1 Create the clean table (already created earlier, so keep this commented)
-- CREATE TABLE sales_clean AS SELECT DISTINCT * FROM sales_transactions;

-- 1.2 Raw rows vs clean rows (duplicates removed)
-- EXPECTED: clean_rows = 27971
SELECT
    (SELECT COUNT(*) FROM sales_transactions) AS raw_rows,
    (SELECT COUNT(*) FROM sales_clean)        AS clean_rows,
    (SELECT COUNT(*) FROM sales_transactions)
      - (SELECT COUNT(*) FROM sales_clean)    AS duplicates_removed;

-- 1.3 Duplicate sale_id check in the clean table
-- EXPECTED: zero rows returned
SELECT sale_id, COUNT(*) AS times_repeated
FROM sales_clean
GROUP BY sale_id
HAVING COUNT(*) > 1;

-- 1.4 NULL check on the important columns
-- EXPECTED: all counts should be 0
SELECT
    SUM(sale_date    IS NULL) AS null_sale_date,
    SUM(total_amount IS NULL) AS null_total_amount,
    SUM(profit       IS NULL) AS null_profit,
    SUM(quantity     IS NULL) AS null_quantity,
    SUM(product_id   IS NULL) AS null_product_id,
    SUM(store_id     IS NULL) AS null_store_id
FROM sales_clean;

-- 1.5 Date range of the data (sales 2023 and 2024)
SELECT
    MIN(sale_date) AS first_sale_date,
    MAX(sale_date) AS last_sale_date,
    COUNT(DISTINCT YEAR(sale_date)) AS years_in_data
FROM sales_clean;

-- 1.6 Return flag values (should only be 0 and 1)
SELECT return_flag, COUNT(*) AS rows_count
FROM sales_clean
GROUP BY return_flag
ORDER BY return_flag;

-- 1.7 Overall totals of the clean table
SELECT
    COUNT(*)                     AS total_rows,
    ROUND(SUM(total_amount), 2)  AS total_sales_all_years,
    ROUND(SUM(profit), 2)        AS total_profit_all_years,
    SUM(quantity)                AS total_quantity_all_years
FROM sales_clean;


/* ==========================================================================
   SECTION 2 : KPI VERIFICATION (the 6 KPI cards on every dashboard)
   ========================================================================== */

-- 2.1 Sales by year
-- EXPECTED: 2023 = about 10.97 L, 2024 = about 12.53 L
SELECT YEAR(sale_date) AS yr,
       ROUND(SUM(total_amount), 2) AS sales
FROM sales_clean
GROUP BY YEAR(sale_date)
ORDER BY yr;

-- 2.2 Total Sales 2024
-- EXPECTED: about 12.53 L
SELECT ROUND(SUM(total_amount), 2) AS sales_2024
FROM sales_clean
WHERE YEAR(sale_date) = 2024;

-- 2.3 Sales Growth % (2024 vs 2023)
-- EXPECTED: 14.24
SELECT
    ROUND(SUM(CASE WHEN YEAR(sale_date) = 2024 THEN total_amount END), 2) AS sales_2024,
    ROUND(SUM(CASE WHEN YEAR(sale_date) = 2023 THEN total_amount END), 2) AS sales_2023,
    ROUND(
        (SUM(CASE WHEN YEAR(sale_date) = 2024 THEN total_amount END)
       - SUM(CASE WHEN YEAR(sale_date) = 2023 THEN total_amount END))
       / SUM(CASE WHEN YEAR(sale_date) = 2023 THEN total_amount END) * 100, 2
    ) AS growth_pct
FROM sales_clean;

-- 2.4 Gross Profit, Gross Margin %, Net Quantity, Return Rate % (2024)
-- EXPECTED: gross_profit 207889.65 | margin_pct 18.67 | net_qty 15440 | return_rate_pct 1.15
SELECT
    ROUND(SUM(profit), 2) AS gross_profit,
    ROUND(SUM(profit) / SUM(total_amount - gst_amount) * 100, 2) AS margin_pct,
    SUM(CASE WHEN return_flag = 1 THEN -quantity ELSE quantity END) AS net_qty,
    ROUND(SUM(return_flag) / COUNT(*) * 100, 2) AS return_rate_pct
FROM sales_clean
WHERE YEAR(sale_date) = 2024;

-- 2.5 All 6 KPIs together in ONE result (good for a single screenshot)
SELECT 'Sales 2024' AS kpi, ROUND(SUM(total_amount), 2) AS value
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Gross Profit', ROUND(SUM(profit), 2)
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Gross Margin %', ROUND(SUM(profit) / SUM(total_amount - gst_amount) * 100, 2)
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Net Quantity', SUM(CASE WHEN return_flag = 1 THEN -quantity ELSE quantity END)
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Return Rate %', ROUND(SUM(return_flag) / COUNT(*) * 100, 2)
FROM sales_clean WHERE YEAR(sale_date) = 2024;


/* ==========================================================================
   SECTION 3 : TREND AND CHANNEL ANALYSIS
   ========================================================================== */

-- 3.1 Monthly sales trend (2023 vs 2024) - matches the line chart
SELECT YEAR(sale_date)  AS yr,
       MONTH(sale_date) AS mth,
       ROUND(SUM(total_amount), 2) AS sales
FROM sales_clean
GROUP BY YEAR(sale_date), MONTH(sale_date)
ORDER BY yr, mth;

-- 3.2 Best and worst month of 2024
SELECT MONTH(sale_date) AS mth,
       ROUND(SUM(total_amount), 2) AS sales
FROM sales_clean
WHERE YEAR(sale_date) = 2024
GROUP BY MONTH(sale_date)
ORDER BY sales DESC;

-- 3.3 Channel contribution % (2024) - matches the donut / pie chart
-- EXPECTED: around 62.9%, 23.1% and 14.0% (as on the Excel dashboard)
SELECT channel_type,
       ROUND(SUM(total_amount), 2) AS sales,
       ROUND(SUM(total_amount) * 100 / SUM(SUM(total_amount)) OVER (), 1) AS pct
FROM sales_clean
WHERE YEAR(sale_date) = 2024
GROUP BY channel_type
ORDER BY sales DESC;

-- 3.4 Channel wise profit and return rate (2024)
SELECT channel_type,
       ROUND(SUM(profit), 2) AS gross_profit,
       ROUND(SUM(return_flag) / COUNT(*) * 100, 2) AS return_rate_pct
FROM sales_clean
WHERE YEAR(sale_date) = 2024
GROUP BY channel_type
ORDER BY gross_profit DESC;


/* ==========================================================================
   SECTION 4 : TOP 10 ANALYSIS (products, categories, stores)
   ========================================================================== */

-- 4.1 Top 10 Products by revenue (2024)
-- EXPECTED: Surf Excel Matic Front Load - 1kg on top with 59219
SELECT CONCAT(p.product_name, ' - ', p.pack_size) AS label,
       ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s
JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY label
ORDER BY sales DESC
LIMIT 10;

-- 4.2 Top 10 Categories by revenue (2024)
-- EXPECTED: Dairy on top with 257695
SELECT CASE WHEN LOWER(TRIM(p.category)) = 'dairy' THEN 'Dairy'
            ELSE TRIM(p.category) END AS cat,
       ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s
JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY cat
ORDER BY sales DESC
LIMIT 10;

-- 4.3 Top 10 Stores by revenue (2024)
-- EXPECTED: MegaMart Central on top with 129704
SELECT st.store_name,
       ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s
JOIN stores st ON st.store_id = s.store_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY st.store_name
ORDER BY sales DESC
LIMIT 10;

-- 4.4 Category wise gross margin % (2024)
SELECT CASE WHEN LOWER(TRIM(p.category)) = 'dairy' THEN 'Dairy'
            ELSE TRIM(p.category) END AS cat,
       ROUND(SUM(s.profit), 2) AS gross_profit,
       ROUND(SUM(s.profit) / SUM(s.total_amount - s.gst_amount) * 100, 2) AS margin_pct
FROM sales_clean s
JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY cat
ORDER BY gross_profit DESC;

-- 4.5 Top 5 Products by quantity sold (2024)
SELECT CONCAT(p.product_name, ' - ', p.pack_size) AS label,
       SUM(s.quantity) AS units_sold
FROM sales_clean s
JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY label
ORDER BY units_sold DESC
LIMIT 5;

-- 4.6 Products with the highest return rate (2024), minimum 50 sales rows
SELECT CONCAT(p.product_name, ' - ', p.pack_size) AS label,
       COUNT(*) AS sales_rows,
       ROUND(SUM(s.return_flag) / COUNT(*) * 100, 2) AS return_rate_pct
FROM sales_clean s
JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY label
HAVING COUNT(*) >= 50
ORDER BY return_rate_pct DESC
LIMIT 10;


/* ==========================================================================
   SECTION 5 : FINAL RECONCILIATION (dashboard value vs SQL value)
   Compare each row with Excel, Tableau and Power BI.
   ========================================================================== */

-- Dashboard values (typed from the dashboards) vs SQL values
SELECT 'Sales 2024 (Rs)'      AS kpi, 'Rs 12.53 L' AS dashboard_value,
       CONCAT('Rs ', ROUND(SUM(total_amount) / 100000, 2), ' L') AS sql_value
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Gross Profit (Rs)', 'Rs 2.08 L',
       CONCAT('Rs ', ROUND(SUM(profit) / 100000, 2), ' L')
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Gross Margin %', '18.67 %',
       CONCAT(ROUND(SUM(profit) / SUM(total_amount - gst_amount) * 100, 2), ' %')
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Net Quantity', '15,440',
       FORMAT(SUM(CASE WHEN return_flag = 1 THEN -quantity ELSE quantity END), 0)
FROM sales_clean WHERE YEAR(sale_date) = 2024
UNION ALL
SELECT 'Return Rate %', '1.15 %',
       CONCAT(ROUND(SUM(return_flag) / COUNT(*) * 100, 2), ' %')
FROM sales_clean WHERE YEAR(sale_date) = 2024;

/* ==========================  END OF SCRIPT  =============================== */
