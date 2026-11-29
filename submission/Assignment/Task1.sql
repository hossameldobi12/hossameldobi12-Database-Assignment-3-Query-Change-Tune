--  01 Tasks — Exactly What to Do
USE LmsTrainingLab;
GO

-- 1.1
SELECT
    Id,
    StudentId,
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
   ( TotalAmount - PaidAmount ) AS RemainingAmount,
    DATEDIFF(DAY, DueAtUtc, GETUTCDATE()) AS DaysLate
INTO #FINANCEREPORT
FROM finance.Invoices
WHERE DueAtUtc < GETUTCDATE()
AND PaidAmount < TotalAmount;

SELECT * FROM #FINANCEREPORT ;

-- 1.2  &  1.3
SELECT * ,
    CASE 
       WHEN DaysLate > 60 OR RemainingAmount > 10000 THEN 'Urgent'
       WHEN DaysLate > 30 THEN 'Medium'
       ELSE 'Low'
       END AS PRIORITY
FROM #FINANCEREPORT 
ORDER BY 
      CASE 
       WHEN DaysLate > 60 OR RemainingAmount > 10000  THEN 1
       WHEN DaysLate > 30 THEN 2
       ELSE  3
       END ASC , RemainingAmount DESC ;