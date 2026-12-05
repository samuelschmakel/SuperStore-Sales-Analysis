DROP TABLE IF EXISTS dbo.DimGeography;
GO

CREATE TABLE dbo.DimGeography (
	GeographyKey INT IDENTITY(1,1) PRIMARY KEY,
	Country NVARCHAR(50),
	Region NVARCHAR(50),
	State NVARCHAR(50),
	City NVARCHAR(50)
);
GO

INSERT INTO dbo.DimGeography (Country, Region, State, City)
SELECT DISTINCT Country, Region, State, City
FROM dbo.[Sample_ Superstore];
GO