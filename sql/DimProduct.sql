DROP TABLE IF EXISTS dbo.DimProduct;
GO

CREATE TABLE dbo.DimProduct (
	ProductKey INT IDENTITY(1,1) PRIMARY KEY,
	ProductID NVARCHAR(50) NOT NULL,
	Category NVARCHAR(255),
	SubCategory NVARCHAR(255),
	ProductName NVARCHAR(255)
);
GO

INSERT INTO dbo.DimProduct (ProductID, Category, SubCategory, ProductName)
SELECT Product_ID,
	   MIN(Category),
	   MIN([Sub_Category]),
	   MIN([Product_Name])
FROM dbo.[Sample_ Superstore]
GROUP BY Product_ID
GO