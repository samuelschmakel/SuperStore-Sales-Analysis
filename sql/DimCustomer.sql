DROP TABLE IF EXISTS dbo.DimCustomer;
GO

CREATE TABLE dbo.DimCustomer (
	CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
	CustomerID NVARCHAR(50) NOT NULL,
	Segment NVARCHAR(255)
);
GO

INSERT INTO dbo.DimCustomer (CustomerID, Segment)
SELECT Customer_ID,
	   MIN(Segment)
FROM dbo.[Sample_ Superstore]
GROUP BY Customer_ID;
GO