--Task 8 — When the Estimate Is Wrong

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT TOP (1000000)
    Id,
    OccurredAtUtc,
    ActionCode
FROM operations.AuditLogs
ORDER BY OccurredAtUtc DESC;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


CREATE INDEX IX_AuditLogs_OccurredAtUtc
ON operations.AuditLogs (OccurredAtUtc DESC)
INCLUDE (Id, ActionCode);