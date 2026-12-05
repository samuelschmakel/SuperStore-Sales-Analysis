DROP TABLE IF EXISTS dbo.DimDate;
GO

CREATE TABLE dbo.DimDate (
    DateKey      INT          NOT NULL PRIMARY KEY,  -- e.g. 20170315
    FullDate     DATE         NOT NULL UNIQUE,
    [Year]       SMALLINT     NOT NULL,
    [Quarter]    TINYINT      NOT NULL,
    QuarterName  CHAR(2)      NOT NULL,              -- 'Q1'
    [Month]      TINYINT      NOT NULL,
    [MonthName]  NVARCHAR(10) NOT NULL,              -- 'March'
    MonthShort   CHAR(3)      NOT NULL,              -- 'Mar'
    YearMonth    CHAR(7)      NOT NULL,              -- '2017-03'
    DayOfMonth   TINYINT      NOT NULL,
    DayOfWeek    TINYINT      NOT NULL,              -- 1 = Monday ... 7 = Sunday
    [DayName]    NVARCHAR(10) NOT NULL,
    IsWeekend    BIT          NOT NULL,
    WeekOfYear   TINYINT      NOT NULL               -- ISO week
);
GO

DECLARE @Start DATE, @End DATE;

SELECT @Start = DATEFROMPARTS(YEAR(MIN(Order_Date)), 1, 1),
       @End   = DATEFROMPARTS(YEAR(MAX(Ship_Date)), 12, 31)
FROM dbo.[Sample_ Superstore];

WITH Numbers AS (
    SELECT TOP (DATEDIFF(DAY, @Start, @End) + 1)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM sys.all_objects a CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.DimDate
SELECT
    YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d),
    d,
    YEAR(d),
    DATEPART(QUARTER, d),
    'Q' + CAST(DATEPART(QUARTER, d) AS CHAR(1)),
    MONTH(d),
    DATENAME(MONTH, d),
    LEFT(DATENAME(MONTH, d), 3),
    FORMAT(d, 'yyyy-MM'),
    DAY(d),
    dow,
    DATENAME(WEEKDAY, d),
    CASE WHEN dow >= 6 THEN 1 ELSE 0 END,
    DATEPART(ISO_WEEK, d)
FROM Numbers
CROSS APPLY (SELECT DATEADD(DAY, n, @Start) AS d) AS x
CROSS APPLY (SELECT DATEDIFF(DAY, '19000101', d) % 7 + 1 AS dow) AS y;  -- 1900-01-01 was a Monday
GO