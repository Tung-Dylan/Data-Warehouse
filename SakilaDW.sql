CREATE DATABASE SakilaDW;

USE SakilaDW;
GO

-- DIMENSION TABLES
CREATE TABLE dbo.DimDate
(
    DateKey        INT           NOT NULL PRIMARY KEY,   -- yyyymmdd
    FullDate       DATE          NOT NULL,
    [Day]          TINYINT       NOT NULL,
    [Month]        TINYINT       NOT NULL,
    MonthName      NVARCHAR(20)  NOT NULL,
    [Quarter]      TINYINT       NOT NULL,
    [Year]         SMALLINT      NOT NULL,
    WeekOfYear     TINYINT       NOT NULL,
    DayOfWeek      TINYINT       NOT NULL,
    IsWeekend      BIT           NOT NULL
);
GO

CREATE TABLE dbo.DimStore
(
    StoreKey            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    StoreAlternativeKey INT               NOT NULL,
    ManageStaffId       INT               NULL,
    City                NVARCHAR(100)     NULL,
    Country             NVARCHAR(100)     NULL

	CONSTRAINT UQ_DimStore_StoreAlternativeKey UNIQUE (StoreAlternativeKey)
);
GO

CREATE TABLE dbo.DimCustomer
(
    CustomerKey             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CustomerAlternateKey    INT               NOT NULL,
    StoreKey                INT               NULL,
    FirstName               NVARCHAR(100)     NOT NULL,
    LastName                NVARCHAR(100)     NOT NULL,
    Email                   NVARCHAR(255)     NULL,
    City                    NVARCHAR(100)     NULL,
    Country                 NVARCHAR(100)     NULL,
    StartDate               DATE              NOT NULL,
    EndDate                 DATE              NULL,
    IsCurrent               BIT               NOT NULL DEFAULT 1,

	CONSTRAINT FK_DimCustomer_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey)
);
GO

CREATE TABLE dbo.DimStaff
(
    StaffKey                INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    StaffAlternativeKey     INT               NOT NULL,
    StoreKey                INT               NULL,
    FirstName               NVARCHAR(100)     NOT NULL,
    LastName                NVARCHAR(100)     NOT NULL,
    --Username                NVARCHAR(100)     NULL,
    --[Password]              NVARCHAR(255)     NULL,
    --Email                   NVARCHAR(255)     NULL,
    Picture                 VARBINARY(MAX)    NULL,
    City                    NVARCHAR(100)     NULL,
    Country                 NVARCHAR(100)     NULL,
    StartDate               DATE              NOT NULL,
    EndDate                 DATE              NULL,
    IsCurrent               BIT               NOT NULL DEFAULT 1,

	CONSTRAINT FK_DimStaff_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey)
);
GO

CREATE TABLE dbo.DimCategory
(
    CategoryKey             INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CategoryAlternateKey    INT               NOT NULL,
    [Name]                  NVARCHAR(100)     NOT NULL

	CONSTRAINT UQ_DimCategory_CategoryAlternateKey UNIQUE (CategoryAlternateKey)
);
GO

CREATE TABLE dbo.DimActor
(
    ActorKey                INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ActorAlternateKey       INT               NOT NULL,
    FirstName               NVARCHAR(100)     NOT NULL,
    LastName                NVARCHAR(100)     NOT NULL,

	CONSTRAINT UQ_DimActor_ActorAlternateKey UNIQUE (ActorAlternateKey)
);
GO

CREATE TABLE dbo.DimFilm
(
    FilmKey                 INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FilmAlternateKey        INT               NOT NULL,
    Title                   NVARCHAR(255)     NOT NULL,
    [Description]           NVARCHAR(MAX)     NULL,
    ReleaseYear             SMALLINT          NULL,
    [Language]              NVARCHAR(100)     NULL,
    OriginalLanguage        NVARCHAR(100)     NULL,
    RentalDuration          INT               NULL,
    RentalRate              DECIMAL(10,2)     NULL,
    [Length]                INT               NULL,
    ReplacementCost         DECIMAL(10,2)     NULL,
    Rating                  NVARCHAR(20)      NULL,
    SpecialFeature          NVARCHAR(255)     NULL,
    StartDate               DATE              NOT NULL,
    EndDate                 DATE              NULL,
    IsCurrent               BIT               NOT NULL DEFAULT 1
);
GO

CREATE TABLE dbo.DimInventory
(
    InventoryKey            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FilmKey                 INT               NOT NULL,
    StoreKey                INT               NOT NULL,
    StartDate               DATE              NOT NULL,
    EndDate                 DATE              NULL,
    IsCurrent               BIT               NOT NULL DEFAULT 1,

	CONSTRAINT FK_DimInventory_DimFilm
		FOREIGN KEY (FilmKey) REFERENCES dbo.DimFilm(FilmKey),
	CONSTRAINT FK_DimInventory_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey)
);
GO

-- =========================================
-- 4. BRIDGE TABLES
-- =========================================

CREATE TABLE dbo.BridgeFilmCategory
(
    BridgeKey       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FilmKey         INT               NOT NULL,
    CategoryKey     INT               NOT NULL,

	CONSTRAINT FK_BridgeFilmCategory_DimFilm
		FOREIGN KEY (FilmKey) REFERENCES dbo.DimFilm(FilmKey),
	CONSTRAINT FK_BridgeFilmCategory_DimCategory
		FOREIGN KEY (CategoryKey) REFERENCES dbo.DimCategory(CategoryKey)
);
GO

CREATE TABLE dbo.BridgeFilmActor
(
    BridgeKey       INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FilmKey         INT               NOT NULL,
    ActorKey        INT               NOT NULL,

	CONSTRAINT FK_BridgeFilmActor_DimFilm
		FOREIGN KEY (FilmKey) REFERENCES dbo.DimFilm(FilmKey),
	CONSTRAINT FK_BridgeFilmActor_DimActor
		FOREIGN KEY (ActorKey) REFERENCES dbo.DimActor(ActorKey)
);
GO

-- =========================================
-- 5. FACT TABLES
-- =========================================

CREATE TABLE dbo.FactCustomerBehavior
(
    CustomerKey             INT             NOT NULL,
    DateKey                 INT             NOT NULL,
    TotalRentals            INT             NULL,
    TotalRentalDuration     INT             NULL,
    TotalSpent              DECIMAL(18,2)   NULL,
    AvgSpent                DECIMAL(18,2)   NULL,
    AvgRentalDuration       DECIMAL(18,2)   NULL,
    
	CONSTRAINT PK_FactCustomerBehavior PRIMARY KEY (CustomerKey, DateKey),

	CONSTRAINT FK_FactCustomerBehavior_DimCustomer
		FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomer(CustomerKey),
	CONSTRAINT FK_FactCustomerBehavior_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactStoreSnapshot
(
    StoreKey        INT             NOT NULL,
    DateKey         INT             NOT NULL,
    DailyRevenue    DECIMAL(18,2)   NULL,
    DailyRentals    INT             NULL,

    CONSTRAINT PK_FactStoreSnapshot PRIMARY KEY (StoreKey, DateKey),

	CONSTRAINT FK_FactStoreSnapshot_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey),

	CONSTRAINT FK_FactStoreSnapshot_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactCustomerSnapshot
(
    CustomerKey         INT             NOT NULL,
    DateKey             INT             NOT NULL,
    TotalRentalsToDate  INT             NULL,
    TotalSpentToDate    DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactCustomerSnapshot PRIMARY KEY (CustomerKey, DateKey),

	CONSTRAINT FK_FactCustomerSnapshot_DimCustomer
		FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomer(CustomerKey),

	CONSTRAINT FK_FactCustomerSnapshot_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactRentalRevenue
(
    CustomerKey         INT             NOT NULL,
    InventoryKey        INT             NOT NULL,
    StaffKey            INT             NOT NULL,
    PaymentDate         INT             NOT NULL,   -- DateKey
    PaymentAmount       DECIMAL(18,2)   NULL,
    RentalCount         INT             NULL,
    RentalDuration      INT             NULL,
    OverPayment         DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactRentalRevenue PRIMARY KEY (CustomerKey, InventoryKey, StaffKey, PaymentDate),

	CONSTRAINT FK_FactRentalRevenue_DimCustomer
		FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomer(CustomerKey),

	CONSTRAINT FK_FactRentalRevenue_DimInventory
		FOREIGN KEY (InventoryKey) REFERENCES dbo.DimInventory(InventoryKey),

	CONSTRAINT FK_FactRentalRevenue_DimStaff
		FOREIGN KEY (StaffKey) REFERENCES dbo.DimStaff(StaffKey),

	CONSTRAINT FK_FactRentalRevenue_DimDate
		FOREIGN KEY (PaymentDate) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactFilmSnapshot
(
    FilmKey                 INT             NOT NULL,
    DateKey                 INT             NOT NULL,
    TotalRentalsToDate      INT             NULL,
    DailyRentals            INT             NULL,
    DailyRevenue            DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactFilmSnapshot PRIMARY KEY (FilmKey, DateKey),

	CONSTRAINT FK_FactFilmSnapshot_DimFilm
		FOREIGN KEY (FilmKey) REFERENCES dbo.DimFilm(FilmKey),

	CONSTRAINT FK_FactFilmSnapshot_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactStorePerformance
(
    StoreKey                INT             NOT NULL,
    DateKey                 INT             NOT NULL,
    TotalRevenue            DECIMAL(18,2)   NULL,
    TotalRentals            INT             NULL,
    UniqueCustomers         INT             NULL,
    AvgRevenuePerCustomer   DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactStorePerformance PRIMARY KEY (StoreKey, DateKey),

	CONSTRAINT FK_FactStorePerformance_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey),

	CONSTRAINT FK_FactStorePerformance_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactStaffPerformance
(
    StaffKey                INT             NOT NULL,
    DateKey                 INT             NOT NULL,
    StoreKey                INT             NOT NULL,
    TotalRentals            INT             NULL,
    TotalRevenue            DECIMAL(18,2)   NULL,
    AvgRevenuePerRental     DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactStaffPerformance PRIMARY KEY (StaffKey, DateKey, StoreKey),

	CONSTRAINT FK_FactStaffPerformance_DimStaff
		FOREIGN KEY (StaffKey) REFERENCES dbo.DimStaff(StaffKey),

	CONSTRAINT FK_FactStaffPerformance_DimStore
		FOREIGN KEY (StoreKey) REFERENCES dbo.DimStore(StoreKey),

	CONSTRAINT FK_FactStaffPerformance_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactFilmPerformance
(
    FilmKey                 INT             NOT NULL,
    DateKey                 INT             NOT NULL,
    TotalRentals            INT             NULL,
    TotalRentalDuration     INT             NULL,
    AvgRevenuePerRental     DECIMAL(18,2)   NULL,
    AvgRentalDuration       DECIMAL(18,2)   NULL,

    CONSTRAINT PK_FactFilmPerformance PRIMARY KEY (FilmKey, DateKey),

	CONSTRAINT FK_FactFilmPerformance_DimFilm
		FOREIGN KEY (FilmKey) REFERENCES dbo.DimFilm(FilmKey),

	CONSTRAINT FK_FactFilmPerformance_DimDate
		FOREIGN KEY (DateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

CREATE TABLE dbo.FactRental
(
    RentalKey           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CustomerKey         INT               NOT NULL,
    InventoryKey        INT               NOT NULL,
    StaffKey            INT               NOT NULL,
    RentalDateKey       INT               NOT NULL,
    RentalDuration      INT               NULL,
    RentalCount         INT               NULL,
    LateDate            INT               NULL,

	CONSTRAINT FK_FactRental_DimCustomer
		FOREIGN KEY (CustomerKey) REFERENCES dbo.DimCustomer(CustomerKey),

	CONSTRAINT FK_FactRental_DimInventory
		FOREIGN KEY (InventoryKey) REFERENCES dbo.DimInventory(InventoryKey),

	CONSTRAINT FK_FactRental_DimStaff
		FOREIGN KEY (StaffKey) REFERENCES dbo.DimStaff(StaffKey),

	CONSTRAINT FK_FactRental_DimDate
		FOREIGN KEY (RentalDateKey) REFERENCES dbo.DimDate(DateKey)
);
GO

Create table ControlTable (
	LoadID int identity(1,1),
	Entity varchar(50),
	RowsEffected int,
	MaxDate date NULL,
	INFO varchar(150),
	LastPackageRun datetime default GETDATE()
);









