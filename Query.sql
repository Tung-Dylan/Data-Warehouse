TRUNCATE TABLE ControlTable;

-- Bật CDC cho DataBase sakila
EXEC sys.sp_cdc_enable_db;

SELECT name, is_cdc_enabled
FROM sys.databases
WHERE name = 'sakila';

-- Tạo bảng Watermark để lưu lại mốc xử lý
CREATE TABLE dbo.CDC_Watermark
(
    EntityName      VARCHAR(100) PRIMARY KEY,
    LastStartLSN    VARBINARY(10) NULL,
    LastEndLSN      VARBINARY(10) NULL,
    LastRunTime     DATETIME DEFAULT GETDATE(),
    LastStatus      VARCHAR(20) NULL,
    LastInfo        VARCHAR(200) NULL
);
GO

-- CDC cho bảng Customer
EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'customer',
    @role_name     = NULL,
    @supports_net_changes = 1;
GO

-- Kiểm tra lại
SELECT 
    s.name AS schema_name,
    t.name AS table_name,
    t.is_tracked_by_cdc
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE t.name = 'customer';


-- Kiểm tra thêm bảng CDC
SELECT
    s.name AS schema_name,
    t.name AS table_name
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE s.name = 'cdc';


INSERT INTO dbo.CDC_Watermark
(
    EntityName,
    LastStartLSN,
    LastEndLSN,
    LastRunTime,
    LastStatus,
    LastInfo
)
VALUES
(
    'DimCustomer',
    NULL,
    NULL,
    GETDATE(),
    'INIT',
    'CDC watermark initialized'
);
GO

SELECT * FROM dbo.CDC_Watermark;

-- Tạo sự thay đổi ở Source sakila
INSERT INTO dbo.customer
(
    store_id,
    first_name,
    last_name,
    email,
    address_id,
    active,
    create_date,
    last_update
)
VALUES
(
    1,
    'CDC',
    'LSN_TEST',
    'cdc_lsn@test.com',
    1,
    'Y',
    GETDATE(),
    GETDATE()
);

UPDATE dbo.customer
SET
    first_name = 'CDC_LSN_UPDATE',
    email = 'cdc_lsn_update@test.com',
    last_update = GETDATE()
WHERE customer_id = 1;

--------------------------------
SELECT *
FROM dbo.CDC_Watermark
WHERE EntityName = 'DimCustomer';


-- CDC cho bảng Store
EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'store',
    @role_name     = NULL,
    @supports_net_changes = 1;

SELECT 
    s.name AS schema_name,
    t.name AS table_name,
    t.is_tracked_by_cdc
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE t.name = 'store';


INSERT INTO dbo.CDC_Watermark
(
    EntityName,
    LastStartLSN,
    LastEndLSN,
    LastRunTime,
    LastStatus,
    LastInfo
)
VALUES
(
    'DimStore',
    NULL,
    NULL,
    GETDATE(),
    'INIT',
    'CDC watermark initialized'
);


UPDATE dbo.store
SET manager_staff_id = manager_staff_id + 1
WHERE store_id = 1;

----------------------------

SELECT *
FROM dbo.CDC_Watermark
WHERE EntityName = 'DimStore';

------------------------
-- CDC cho bảng FACT
EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'rental',
    @role_name     = NULL,
    @supports_net_changes = 1;

SELECT 
    s.name AS schema_name,
    t.name AS table_name,
    t.is_tracked_by_cdc
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
WHERE t.name = 'rental';

INSERT INTO dbo.CDC_Watermark
(
    EntityName,
    LastStartLSN,
    LastEndLSN,
    LastRunTime,
    LastStatus,
    LastInfo
)
VALUES
(
    'FactCustomerBehavior',
    NULL,
    NULL,
    GETDATE(),
    'INIT',
    'CDC watermark initialized'
);

SELECT *
FROM dbo.CDC_Watermark
WHERE EntityName = 'FactCustomerBehavior';

TRUNCATE TABLE ControlTable;

-- CDC cho FactStoreSnapshot
INSERT INTO dbo.CDC_Watermark
(
    EntityName,
    LastStartLSN,
    LastEndLSN,
    LastRunTime,
    LastStatus,
    LastInfo
)
VALUES
(
    'FactStoreSnapshot',
    NULL,
    NULL,
    GETDATE(),
    'INIT',
    'CDC watermark initialized'
);

-- CDC cho FactCustomerSnapshot
EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'payment',
    @role_name     = NULL,
    @supports_net_changes = 1;

INSERT INTO dbo.CDC_Watermark
(
    EntityName,
    LastStartLSN,
    LastEndLSN,
    LastRunTime,
    LastStatus,
    LastInfo
)
VALUES
(
    'FactCustomerSnapshot',
    NULL,
    NULL,
    GETDATE(),
    'INIT',
    'CDC watermark initialized'
);

-------------------------------------
-- CDC Cho DimStaff
EXEC sys.sp_cdc_enable_db;

EXEC sys.sp_cdc_enable_table
    @source_schema = 'dbo',
    @source_name   = 'staff',
    @role_name     = NULL,
    @supports_net_changes = 1;

