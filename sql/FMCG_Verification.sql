USE fmcg_db;
CREATE TABLE sales_clean AS SELECT DISTINCT * FROM sales_transactions;
SELECT COUNT(*), SUM(total_amount), SUM(profit), SUM(quantity) FROM sales_clean;

USE fmcg_db;
SELECT YEAR(sale_date) AS yr, SUM(total_amount) AS sales
FROM sales_clean
GROUP BY YEAR(sale_date);

USE fmcg_db;
SELECT SUM(profit) AS gross_profit,
       ROUND(SUM(profit) / SUM(total_amount - gst_amount) * 100, 2) AS margin_pct,
       SUM(CASE WHEN return_flag = 1 THEN -quantity ELSE quantity END) AS net_qty,
       ROUND(SUM(return_flag) / COUNT(*) * 100, 2) AS return_rate_pct
FROM sales_clean
WHERE YEAR(sale_date) = 2024;

USE fmcg_db;
SELECT YEAR(sale_date) yr, MONTH(sale_date) mth, ROUND(SUM(total_amount),2) sales
FROM sales_clean GROUP BY yr, mth ORDER BY yr, mth;

SELECT channel_type, ROUND(SUM(total_amount),2) sales,
       ROUND(SUM(total_amount)*100/SUM(SUM(total_amount)) OVER (),1) pct
FROM sales_clean WHERE YEAR(sale_date)=2024 GROUP BY channel_type;

USE fmcg_db;
SELECT CONCAT(p.product_name,' - ',p.pack_size) AS label, ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024 GROUP BY label ORDER BY sales DESC LIMIT 10;

SELECT CASE WHEN LOWER(TRIM(p.category)) = 'dairy' THEN 'Dairy' ELSE TRIM(p.category) END AS cat,
       ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s JOIN products p ON p.product_id = s.product_id
WHERE YEAR(s.sale_date) = 2024 GROUP BY cat ORDER BY sales DESC LIMIT 10;

USE fmcg_db;
SELECT st.store_name, ROUND(SUM(s.total_amount)) AS sales
FROM sales_clean s JOIN stores st ON st.store_id = s.store_id
WHERE YEAR(s.sale_date) = 2024
GROUP BY st.store_name ORDER BY sales DESC LIMIT 10;