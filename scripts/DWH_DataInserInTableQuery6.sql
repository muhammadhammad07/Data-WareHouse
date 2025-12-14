USE DataWarehouse;
GO
CREATE OR ALTER PROCEDURE bronze.load_bronze -- Use CREATE OR ALTER for easier testing
	@TableName NVARCHAR(128),
	@FileName NVARCHAR(256),
	@FilePathPrefix NVARCHAR(500)
AS
BEGIN
	SET NOCOUNT ON; -- Prevents (X rows affected) message from procedures
	DECLARE @StartTime DATETIME;
	DECLARE @EndTime DATE;
	BEGIN TRY
		SET @StartTime = GETDATE();
    
		DECLARE @FullFilePath NVARCHAR(MAX);
		DECLARE @SqlCmd NVARCHAR(MAX);

		SET @FullFilePath = @FilePathPrefix + @FileName;
	
		-- 1. TRUNCATE TABLE
		SET @SqlCmd = N'TRUNCATE TABLE bronze.' + QUOTENAME(@TableName); -- Use QUOTENAME for safety
		EXEC sp_executesql @SqlCmd;

		-- 2. BULK INSERT
		-- Note: We must escape the single quote for the file path correctly.
		SET @SqlCmd = N'BULK INSERT bronze.' + QUOTENAME(@TableName) + ' FROM ' + QUOTENAME(@FullFilePath, '''') +
		N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', TABLOCK)';
		EXEC sp_executesql @SqlCmd;

		-- 3. SELECT COUNT(*) - ERROR FIX APPLIED HERE
   		-- We removed the column alias and the string concatenation to just output the raw count.
		-- The error was due to the complex dynamic SELECT not being handled well by the execution environment.
   		SET @SqlCmd = N'SELECT COUNT(*) AS LoadCount, ' + QUOTENAME(@TableName, '''') + N' AS TableName FROM bronze.' + QUOTENAME(@TableName);
   		EXEC sp_executesql @SqlCmd;
		SET @EndTime = GETDATE();

		PRINT @TableName + ' takes  ' + CAST(DATEDIFF(second, @StartTime, @EndTime) AS NVARCHAR) + ' seconds';
	END TRY
	BEGIN CATCH
	SET @EndTime = GETDATE();
		-- Print the error and duration
		PRINT N'❌ FAILURE: Load for ' + @TableName + ' failed after ' + 
		      CAST(DATEDIFF(second, @StartTime, @EndTime) AS NVARCHAR) + N' seconds.';
		PRINT N'Error: ' + ERROR_MESSAGE();

        -- Re-throw the error for the calling application to handle
        THROW;
	END CATCH
END
GO

EXEC bronze.load_bronze 'crm_cust_info', 'cust_info.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_crm\';
EXEC bronze.load_bronze 'crm_prd_info', 'prd_info.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_crm\';
EXEC bronze.load_bronze 'crm_sales_details', 'sales_details.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_crm\';
EXEC bronze.load_bronze 'erp_loc_a101', 'loc_a101.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_erp\';
EXEC bronze.load_bronze 'erp_cust_az12', 'cust_az12.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_erp\';
EXEC bronze.load_bronze 'erp_px_cat_g1v2', 'px_cat_g1v2.csv', 'D:\Downloads\sql-data-warehouse-project\datasets\source_erp\';


