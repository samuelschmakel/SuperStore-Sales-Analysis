DROP TABLE IF EXISTS dbo.FactSales;
GO

CREATE TABLE dbo.FactSales (
    RowID         INT           NOT NULL PRIMARY KEY,
    OrderID       NVARCHAR(50)  NOT NULL,
    OrderDateKey  INT           NOT NULL REFERENCES dbo.DimDate(DateKey),
    ShipDateKey   INT           NOT NULL REFERENCES dbo.DimDate(DateKey),
    CustomerKey   INT           NOT NULL REFERENCES dbo.DimCustomer(CustomerKey),
    ProductKey    INT           NOT NULL REFERENCES dbo.DimProduct(ProductKey),
    GeographyKey  INT           NOT NULL REFERENCES dbo.DimGeography(GeographyKey),
    ShipMode      NVARCHAR(50)  NOT NULL,
    Sales         DECIMAL(18,4) NOT NULL,
    Quantity      INT           NOT NULL,
    Discount      DECIMAL(5,2)  NOT NULL,
    Profit        DECIMAL(18,4) NULL,
    DaysToShip    INT           NOT NULL
);
GO

INSERT INTO dbo.FactSales
SELECT
    s.Row_ID,
    s.Order_ID,
    YEAR(s.Order_Date) * 10000 + MONTH(s.Order_Date) * 100 + DAY(s.Order_Date),
    YEAR(s.Ship_Date)  * 10000 + MONTH(s.Ship_Date)  * 100 + DAY(s.Ship_Date),
    c.CustomerKey,
    p.ProductKey,
    g.GeographyKey,
    s.Ship_Mode,
    s.Sales,
    s.Quantity,
    s.Discount,
    s.Profit,
    DATEDIFF(DAY, s.Order_Date, s.Ship_Date)
FROM dbo.[Sample_ Superstore] s
LEFT JOIN dbo.DimCustomer  c ON c.CustomerID = s.Customer_ID
LEFT JOIN dbo.DimProduct   p ON p.ProductID  = s.Product_ID
LEFT JOIN dbo.DimGeography g ON g.Country = s.Country
                            AND g.Region  = s.Region
                            AND g.State   = s.State
                            AND g.City    = s.City;
GO