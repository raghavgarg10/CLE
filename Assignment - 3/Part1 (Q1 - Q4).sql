-------- Part 1 – SQL --------------

---- Q3.1. Quarterly Sales vs Budget----

CREATE TABLE sales_lines (
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    category VARCHAR(50),
    amount INT
);

CREATE TABLE category_budget (
    category VARCHAR(50),
    Q1 INT,
    Q2 INT,
    Q3 INT,
    Q4 INT
);

INSERT INTO sales_lines VALUES
(1, '2025-01-15', 'Electronics', 5000),
(2, '2025-02-20', 'Stationery', 800),
(3, '2025-04-03', 'Electronics', 7000),
(4, '2025-05-11', 'Home', 2500),
(5, '2025-06-30', 'Stationery', 600),
(6, '2025-07-19', 'Electronics', 6500),
(7, '2025-08-08', 'Home', 3000),
(8, '2025-10-01', 'Electronics', 9000),
(9, '2025-11-15', 'Stationery', 1200),
(10, '2025-12-24', 'Home', 4000),
(11, '2025-12-26', 'Electronics', 1000);

INSERT INTO category_budget VALUES
('Electronics', 6000, 6000, 7000, 10000),
('Home', 1000, 2000, 3000, 4000),
('Stationery', 1000, 1000, 500, 1500);

SELECT
    category,

    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 1
        THEN amount ELSE 0
    END) AS Q1,

    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 2
        THEN amount ELSE 0
    END) AS Q2,

    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 3
        THEN amount ELSE 0
    END) AS Q3,

    SUM(CASE
        WHEN DATEPART(QUARTER, sale_date) = 4
        THEN amount ELSE 0
    END) AS Q4,

    SUM(amount) AS total

FROM sales_lines

WHERE YEAR(sale_date) = 2025

GROUP BY category;

SELECT category, quarter, budget
FROM category_budget
UNPIVOT
(
    budget FOR quarter IN (Q1, Q2, Q3, Q4)
) AS unpivot_table;


WITH ActualSales AS
(
    SELECT
        category,
        CONCAT('Q', DATEPART(QUARTER, sale_date)) AS quarter,
        SUM(amount) AS actual

    FROM sales_lines

    WHERE YEAR(sale_date) = 2025

    GROUP BY
        category,
        DATEPART(QUARTER, sale_date)
),

Budget AS
(
    SELECT
        category,
        v.quarter,
        v.budget

    FROM category_budget

    CROSS APPLY
    (
        VALUES
            ('Q1', Q1),
            ('Q2', Q2),
            ('Q3', Q3),
            ('Q4', Q4)
    ) v(quarter, budget)
)

SELECT
    b.category,
    b.quarter,
    ISNULL(a.actual, 0) AS actual,
    b.budget,
    ISNULL(a.actual, 0) - b.budget AS variance

FROM Budget b

LEFT JOIN ActualSales a
    ON b.category = a.category
    AND b.quarter = a.quarter

ORDER BY
    b.category,
    b.quarter;

----------- Q3.2. Sync the Product Master -------------------

CREATE TABLE product_master (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    price INT,
    is_active BIT
);

CREATE TABLE product_staging (
    product_id VARCHAR(10),
    product_name VARCHAR(100),
    price INT,
    is_deleted CHAR(1)
);

INSERT INTO product_master VALUES
('P1', 'Wireless Mouse', 799, 1),
('P2', 'USB-C Hub', 1999, 1),
('P3', 'Notebook A5', 120, 1),
('P4', 'Gel Pen Pack', 250, 1);

INSERT INTO product_staging VALUES
('P2', 'USB-C Hub 7-in-1', 2199, 'N'),
('P3', 'Notebook A5', 120, 'N'),
('P4', 'Gel Pen Pack', 250, 'Y'),
('P5', 'Desk Lamp', 1499, 'N'),
('P6', 'Water Bottle', 499, 'N');

Select * from product_master;
Select * from product_staging;

DECLARE @Actions TABLE
(
    product_id VARCHAR(10),
    action VARCHAR(10)
);

MERGE product_master AS target

USING product_staging AS source

ON target.product_id = source.product_id

WHEN MATCHED
    AND source.is_deleted = 'N'
    AND
    (
        target.product_name <> source.product_name
        OR target.price <> source.price
    )

THEN
    UPDATE SET
        target.product_name = source.product_name,
        target.price = source.price

WHEN MATCHED
    AND source.is_deleted = 'Y'

THEN DELETE

WHEN NOT MATCHED BY TARGET
    AND source.is_deleted = 'N'

THEN
    INSERT
    (
        product_id,
        product_name,
        price,
        is_active
    )

    VALUES
    (
        source.product_id,
        source.product_name,
        source.price,
        1
    )

OUTPUT
    COALESCE(inserted.product_id, deleted.product_id),
    $ACTION

INTO @Actions;

SELECT *
FROM @Actions
ORDER BY product_id;

SELECT *
FROM product_master
ORDER BY product_id;

--------------- Q3.3. Keep Address History in CustomerDim -------------------

CREATE TABLE CustomerDim
(
    CustomerID INT,
    CustomerName VARCHAR(100),
    [Address] VARCHAR(100),
    EffectiveStartDate DATE,
    EffectiveEndDate DATE,
    IsCurrent BIT
);

INSERT INTO CustomerDim VALUES
(1, 'John Doe', '123 Main St', '2023-01-01', '9999-12-31', 1),
(2, 'Alice Johnson', '456 Elm St', '2023-01-01', '9999-12-31', 1),
(3, 'Bob Smith', '789 Oak St', '2023-01-01', '9999-12-31', 1);

GO

CREATE TRIGGER trg_dim
ON CustomerDim
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE cd
    SET
        EffectiveEndDate = DATEADD(DAY, -1, '2026-10-01')
        IsCurrent = 0
    FROM CustomerDim cd
    INNER JOIN inserted i
        ON cd.CustomerID = i.CustomerID
    WHERE cd.IsCurrent = 1
      AND cd.[Address] <> i.[Address];

    INSERT INTO CustomerDim
    (
        CustomerID,
        CustomerName,
        [Address],
        EffectiveStartDate,
        EffectiveEndDate,
        IsCurrent
    )
    SELECT
        i.CustomerID,
        i.CustomerName,
        i.[Address],
        CONVERT(DATE, GETDATE()),
        '9999-12-31',
        1
    FROM inserted i
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM CustomerDim cd
        WHERE cd.CustomerID = i.CustomerID
          AND cd.IsCurrent = 1
          AND cd.[Address] = i.[Address]
    );
END;
GO


INSERT INTO CustomerDim
(CustomerID, CustomerName, [Address])
VALUES
(1, 'John Doe', 'Ajmer'),
(4, 'David Richard', 'Mumbai'),
(3, 'Bob Smith', 'Chennai'),
(5, 'Eva Dsouza', 'Mumbai');


SELECT *
FROM CustomerDim
ORDER BY CustomerID, EffectiveStartDate;

-----------------Q3.4. Make a Slow Customer Lookup Faster---------------------

CREATE TABLE sales_big
(
    order_id INT PRIMARY KEY,
    customer_id VARCHAR(6),
    order_date DATE,
    amount DECIMAL(10,2)
);

INSERT INTO dbo.sales_big
(
    order_id,
    customer_id,
    order_date,
    amount
)
SELECT
    n,
    'C' + RIGHT('0000' + CAST((n-1)%5000 AS VARCHAR(4)),4),
    DATEADD(DAY, (n-1)%1095, CAST('20230101' AS DATE)),
    ((n*37)%5000)+99
FROM
(
    SELECT TOP (500000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
) AS Numbers;

SELECT COUNT(*) AS Total_Records
FROM dbo.sales_big;

SELECT
    order_id,
    order_date,
    amount
FROM dbo.sales_big
WHERE customer_id = 'C0042'
  AND order_date >= '2025-03-01'
  AND order_date < '2025-04-01';


CREATE NONCLUSTERED INDEX IX_sales_big_customer_date
ON dbo.sales_big
(
    customer_id,
    order_date
)
INCLUDE (amount);

SELECT
    order_id,
    order_date,
    amount
FROM dbo.sales_big
WHERE customer_id = 'C0042'
  AND order_date >= '2025-03-01'
  AND order_date < '2025-04-01';
