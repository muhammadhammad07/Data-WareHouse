-- CAN CHECK the Comparison btw silve_layer_data AND bronze_layer_data. TO check how much quality improve 
USE DataWarehouse;

SELECT cst_id,
COUNT(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;

SELECT cst_id,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1;



SELECT prd_id,
count(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1;

SELECT COUNT(*)
FROM bronze.crm_prd_info
WHERE prd_key IS NULL;

/*
prd key breakes into two parts
1) CO-RF-FR-R92B-58 first four character CO-RF connect with id colum
		in table bronze.erp_px_cat_g1v2;
2) CO-RF-FR-R92B-58 After first four character FR-R92B-58 connect with id colum
		in table crm_sales_details
*/


 
-- REPLACE NULL WITH 0
SELECT COUNT(*)
FROM bronze.crm_prd_info
WHERE prd_cost IS NULL;

--CHECK THE CATEGORIES IN PRD_LINE
SELECT prd_line,Count(*)
from bronze.crm_prd_info
GROUP BY prd_line;

-- Check If End_date is Less than Start_date
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- Invalid date check
SELECT sls_due_dt, NULLIF(sls_due_dt, 0)
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0 OR
LEN(sls_due_dt) != 8 OR
sls_due_dt > 20500010 OR
sls_due_dt < 19201010;

-- Check if 'Order Date' is larger than 'Shipping Date' and 'Due Date'
SELECT *
FROM bronze.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt

-- CHECK IF Sales = quantity * Price OR Is it Negative OR NULL
SELECT sls_sales, sls_quantity, sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_price * sls_quantity
OR sls_price IS NULL OR sls_quantity IS NULL OR sls_sales IS NULL
OR sls_price <=0 OR sls_quantity <=0 OR sls_sales <= 0
ORDER BY sls_sales, sls_quantity, sls_price;
USE DataWarehouse;
GO
SELECT 
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4 , LEN(cid))
	 ELSE cid
END AS cid,
CASE WHEN bdate > GETDATE() THEN NULL
	ELSE bdate
END AS bdate,
CASE 
	WHEN UPPER(TRIM(gen)) IN  ('F', 'FEMALE') THEN 'Female'
	WHEN UPPER(TRIM(gen)) IN  ('M', 'MALE') THEN 'Male'
	ELSE 'Unknown'
END AS gen
FROM bronze.erp_cust_az12;

-- Check for unwanted Spaces
SELECT * FROM bronze.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)

-- Data Standardization & Consistency
SELECT DISTINCT
cat
FROM bronze.erp_px_cat_g1v2


SELECT * FROM silver.crm_sales_details;

SELECT * FROM silver.crm_prd_info;

SELECT * FROM silver.crm_cust_info;
 
SELECT * FROM silver.erp_cust_az12;

SELECT * FROM silver.erp_loc_a101;

SELECT * FROM silver.erp_px_cat_g1v2;