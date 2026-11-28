--Task 7 — Make It Faster

CREATE INDEX IX_Users_Email ON [identity].Users (Email) INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName ON [identity].Users (LastName) INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);


-- Task 7.1 - Before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    Id,
    Email
FROM [identity].[Users]
WHERE YEAR(CreatedAtUtc) = 2026
  AND MONTH(CreatedAtUtc) = 3;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- Task 7.1 - After Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    Id,
    Email
FROM [identity].[Users]
WHERE CreatedAtUtc >= '2026-03-01'
  AND CreatedAtUtc < '2026-04-01';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


--Task 7.2 Before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT
    Id,
    InvoiceId,
    Amount
FROM finance.Payments
WHERE DATEDIFF(
    DAY,
    PaidAtUtc,
    SYSUTCDATETIME()
) <= 30;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


-- Task 7.2 - After Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Now DATETIME2 = SYSUTCDATETIME();

SELECT
    Id,
    InvoiceId,
    Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, @Now)
  AND PaidAtUtc <= @Now;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


--Task 7.3 Before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--Task 7.3 After Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



--Task 7.4 Before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



--Task 7.4 after Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



--Task 7.5 Before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


--Task 7.5 after Optimization
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;




--Task 7.6 before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Email NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


--Task 7.6 after Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Email2 NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email2;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



--Task 7.7 before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL
       OR LastName = @LastName);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



--Task 7.7 after Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @LastName2 NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName2 IS NULL
       OR LastName = @LastName2)
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

--Task 7.8 before Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @InvoiceNumber VARCHAR(50) = 'LAB-INV-2026-000001';

SELECT Id, InvoiceNumber, TotalAmount
FROM finance.Invoices
WHERE (@InvoiceNumber IS NULL
       OR InvoiceNumber = @InvoiceNumber);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


--Task 7.8 after Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @InvoiceNumber2 VARCHAR(50) = 'LAB-INV-2026-000001';

SELECT Id, InvoiceNumber, TotalAmount
FROM finance.Invoices
WHERE (@InvoiceNumber2 IS NULL
       OR InvoiceNumber = @InvoiceNumber2)
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;