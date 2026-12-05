DROP TABLE IF EXISTS dbo.DimShipping;
GO

CREATE TABLE dbo.DimShipping (
	ShippingKey INT IDENTITY(1,1) PRIMARY KEY,
	ShipMode NVARCHAR(50) NOT NULL
);
GO

INSERT INTO dbo.DimShipping (ShipMode)
SELECT Ship_Mode
FROM [dbo].[Sample_ Superstore];
GO