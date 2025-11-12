CREATE TABLE DimDate (
    DateID              INT PRIMARY KEY,       -- Surrogate Key (e.g., YYYYMMDD)
    FullDate            DATE NOT NULL,
    DayNumber           TINYINT,
    DayName             NVARCHAR(20),
    MonthNumber         TINYINT,
    MonthName           NVARCHAR(20),
    QuarterNumber       TINYINT,
    YearNumber          SMALLINT,
    WeekNumber          TINYINT,
    IsWeekend           BIT
);

CREATE TABLE DimProduct (
    ProductID           INT PRIMARY KEY,
    ProductName         NVARCHAR(100),
    ProductNumber       NVARCHAR(50),
    Color               NVARCHAR(15),
    Size                NVARCHAR(10),
    Weight              DECIMAL(8,2),
    ProductLine         NVARCHAR(10),
    Class               NVARCHAR(10),
    Style               NVARCHAR(10),
    SubcategoryName     NVARCHAR(50),
    CategoryName        NVARCHAR(50),
    StandardCost        INT,
    ListPrice           INT,
    DaysToManufacture   INT,
    SellStartDate       DATE,
    SellEndDate         DATE,
    DiscontinuedDate    DATE
);
CREATE TABLE DimCustomer (
    CustomerID          INT PRIMARY KEY,
    CustomerAccount     NVARCHAR(25),
    FirstName           NVARCHAR(50),
    LastName            NVARCHAR(50),
    FullName            NVARCHAR(120),
    StoreName           NVARCHAR(100),
    TerritoryName       NVARCHAR(50),
    Country             NVARCHAR(50),
    EmailAddress        NVARCHAR(100),
    PhoneNumber         NVARCHAR(25)
);
CREATE TABLE DimSalesPerson (
    SalesPersonID       INT PRIMARY KEY,
    EmployeeName        NVARCHAR(100),
    TerritoryName       NVARCHAR(50),
    JobTitle            NVARCHAR(100),
    HireDate            DATE,
    Bonus               INT,
    CommissionPct       DECIMAL(5,2),
    SalesQuota          INT,
    SalesYTD            INT,
    SalesLastYear       INT
);
CREATE TABLE DimAddress (
    AddressID           INT PRIMARY KEY,
    AddressLine1        NVARCHAR(100),
    AddressLine2        NVARCHAR(100),
    City                NVARCHAR(50),
    StateProvince       NVARCHAR(50),
    CountryRegion       NVARCHAR(50),
    PostalCode          NVARCHAR(20)
);
CREATE TABLE DimTerritory (
    TerritoryID         INT PRIMARY KEY,
    TerritoryName       NVARCHAR(50),
    CountryRegionCode   NVARCHAR(10),
    GroupName           NVARCHAR(50)
);
CREATE TABLE DimCurrencyRate (
    CurrencyRateID      INT PRIMARY KEY,
    CurrencyRateDate    DATE,
    FromCurrencyCode    NVARCHAR(10),
    ToCurrencyCode      NVARCHAR(10),
    AverageRate         DECIMAL(18,6),
    EndOfDayRate        DECIMAL(18,6)
);
CREATE TABLE DimSpecialOffer (
    SpecialOfferID      INT PRIMARY KEY,
    Description         NVARCHAR(255),
    DiscountPct         DECIMAL(5,2),
    Type                NVARCHAR(50),
    Category            NVARCHAR(50),
    StartDate           DATE,
    EndDate             DATE,
    MinQty              INT,
    MaxQty              INT
);
CREATE TABLE DimShipMethod (
    ShipMethodID        INT PRIMARY KEY,
    ShipMethodName      NVARCHAR(50),
    ShipBase            INT,
    ShipRate            INT
);
CREATE TABLE DimLocation (
    LocationID          INT PRIMARY KEY,
    LocationName        NVARCHAR(50),
    CostRate            INT,
    Availability        DECIMAL(8,2)
);
CREATE TABLE DimScrapReason (
    ScrapReasonID       INT PRIMARY KEY,
    ScrapReasonName     NVARCHAR(100)
);
CREATE TABLE DimVendor (
    VendorID            INT PRIMARY KEY,
    VendorName          NVARCHAR(100),
    AccountNumber       NVARCHAR(25),
    CreditRating        INT,
    PreferredVendor     BIT,
    ActiveFlag          BIT,
    Country             NVARCHAR(50),
    City                NVARCHAR(50)
);
CREATE TABLE FactSales (
    FactSalesID             BIGINT PRIMARY KEY, -- Surrogate key
    
    -- Foreign Keys (Dimensions)
    FK_DateID               INT,    -- Order Date
    FK_ProductID            INT,
    FK_CustomerID           INT,
    FK_SalesPersonID        INT,
    FK_ShipToAddressID      INT,
    FK_BillToAddressID      INT,
    FK_TerritoryID          INT,
    FK_CurrencyRateID       INT,
    FK_SpecialOfferID       INT,
    FK_ShipMethodID         INT,

    -- Measures
    OrderQty                INT,
    UnitPrice               INT,
    UnitPriceDiscount       INT,
    LineTotal               INT,
    TaxAmt                  INT,
    Freight                 INT,
    TotalDue                INT
);
CREATE TABLE FactProduction (
    FactProductionID        BIGINT PRIMARY KEY, -- Surrogate key

    -- Foreign Keys (Dimensions)
    FK_WorkOrderID          INT,
    FK_ProductID            INT,
    FK_LocationID           INT,
    FK_StartDateID          INT,
    FK_EndDateID            INT,
    FK_ScrapReasonID        INT,

    -- Measures
    OrderQty                INT,
    StockedQty              INT,
    ScrappedQty             INT,
    PlannedCost             INT,
    ActualCost              INT,
    ActualResourceHrs       DECIMAL(18,4)
);
CREATE TABLE FactPurchase (
    FactPurchaseID          BIGINT PRIMARY KEY, -- Surrogate key

    -- Foreign Keys (Dimensions)
    FK_DateID               INT,    -- Order Date
    FK_ProductID            INT,
    FK_VendorID             INT,
    FK_ShipMethodID         INT,

    -- Measures
    OrderQty                INT,
    ReceivedQty             INT,
    RejectedQty             INT,
    StockedQty              INT,
    UnitPrice               INT,
    LineTotal               INT,
    SubTotal                INT,
    TaxAmt                  INT,
    Freight                 INT,
    TotalDue                INT
);

-- fact sales connection 
ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_Customer
    FOREIGN KEY (FK_CustomerID) REFERENCES DimCustomer(CustomerID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_SalesPerson
    FOREIGN KEY (FK_SalesPersonID) REFERENCES DimSalesPerson(SalesPersonID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_ShipToAddress
    FOREIGN KEY (FK_ShipToAddressID) REFERENCES DimAddress(AddressID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_BillToAddress
    FOREIGN KEY (FK_BillToAddressID) REFERENCES DimAddress(AddressID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_Territory
    FOREIGN KEY (FK_TerritoryID) REFERENCES DimTerritory(TerritoryID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_CurrencyRate
    FOREIGN KEY (FK_CurrencyRateID) REFERENCES DimCurrencyRate(CurrencyRateID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_SpecialOffer
    FOREIGN KEY (FK_SpecialOfferID) REFERENCES DimSpecialOffer(SpecialOfferID);

ALTER TABLE FactSales
ADD CONSTRAINT FK_FactSales_ShipMethod
    FOREIGN KEY (FK_ShipMethodID) REFERENCES DimShipMethod(ShipMethodID);
    
-- production sales connection
ALTER TABLE FactProduction
ADD CONSTRAINT FK_FactProduction_Product
    FOREIGN KEY (FK_ProductID) REFERENCES DimProduct(ProductID);

ALTER TABLE FactProduction
ADD CONSTRAINT FK_FactProduction_Location
    FOREIGN KEY (FK_LocationID) REFERENCES DimLocation(LocationID);

ALTER TABLE FactProduction
ADD CONSTRAINT FK_FactProduction_StartDate
    FOREIGN KEY (FK_StartDateID) REFERENCES DimDate(DateID);

ALTER TABLE FactProduction
ADD CONSTRAINT FK_FactProduction_EndDate
    FOREIGN KEY (FK_EndDateID) REFERENCES DimDate(DateID);

-- purchase connection
ALTER TABLE FactPurchase
ADD CONSTRAINT FK_FactPurchase_Date
    FOREIGN KEY (FK_DateID) REFERENCES DimDate(DateID);

ALTER TABLE FactPurchase
ADD CONSTRAINT FK_FactPurchase_Vendor
    FOREIGN KEY (FK_VendorID) REFERENCES DimVendor(VendorID);

ALTER TABLE FactPurchase
ADD CONSTRAINT FK_FactPurchase_ShipMethod
    FOREIGN KEY (FK_ShipMethodID) REFERENCES DimShipMethod(ShipMethodID);
