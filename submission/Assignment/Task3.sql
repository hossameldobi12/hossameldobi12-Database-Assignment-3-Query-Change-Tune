--Task 3 — Invoice Numbers

CREATE SEQUENCE  finance.InvoiceNumber 
    AS BIGINT
        START WITH 1  INCREMENT BY 1

--3.1


SELECT
    CONCAT(
        'LAB-INV-',
        YEAR(GETDATE()),
        '-',
        RIGHT( '000000' + CAST(  NEXT VALUE FOR finance.InvoiceNumber AS VARCHAR(20) ),6)
    ) AS InvoiceNumber;


--3.2
INSERT INTO finance.Invoices
    (InvoiceNumber, StudentId, TermId, CurrencyCode,
     IssuedAtUtc, DueAtUtc, TotalAmount, PaidAmount,
     CreatedAtUtc, Status)
VALUES
    (
        CONCAT(
            'LAB-INV-',
            YEAR(GETDATE()),
            '-',
            RIGHT('000000' + CAST(NEXT VALUE FOR finance.InvoiceNumber AS VARCHAR(20)), 6) ),
       177,
        6,
        'EGP',
        GETUTCDATE(),
        DATEADD(DAY, 30, GETUTCDATE()),
        4500,
        0,
        GETUTCDATE(),
        4
    );

	SELECT * FROM finance.Invoices WHERE StudentId = 177 AND TotalAmount = 4500;



	
--3.3


BEGIN TRANSACTION;
SELECT
       CONCAT(
        'LAB-INV-',
        YEAR(GETDATE()),
        '-',
        RIGHT( '000000' + CAST(  NEXT VALUE FOR finance.InvoiceNumber AS VARCHAR(20) ),6)
    ) AS InvoiceNumber;
 ROLLBACK TRANSACTION;


SELECT
   CONCAT(
        'LAB-INV-',
        YEAR(GETDATE()),
        '-',
        RIGHT( '000000' + CAST(  NEXT VALUE FOR finance.InvoiceNumber AS VARCHAR(20) ),6)
    ) AS NextInvoiceNumber;