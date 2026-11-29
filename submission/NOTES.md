# Collections Query – Execution Plan

## Predicted Operators

1. **Top** → بسبب `TOP (15)`.
2. **Index Scan** → لقراءة بيانات الفواتير.
3. **Join** → لربط Invoices مع StudentProfiles.
4. **Filter** → لتطبيق شروط `WHERE`.
5. **Compute Scalar** → لحساب Remaining و Urgency.
6. **Sort** → لترتيب النتائج حسب Remaining DESC.

## Actual Execution Plan

### Clustered Index Scan
- SQL Server read data from the Invoices clustered index.
- Estimated Rows: 204,678
- Actual Rows: 399,521

### Index Scan
- Used to read data from StudentProfiles.
- Estimated Rows: 419,597
- Actual Rows: 304,953

### Adaptive Join
- Used to join Invoices with StudentProfiles.
- SQL Server can choose between Nested Loops and Hash Join during execution.

### Compute Scalar
- Calculates Remaining and Urgency using the expressions in the SELECT statement.

### Top N Sort
- Sorts the results by Remaining in descending order.
- Keeps only the top 15 rows.

### Parallelism (Gather Streams)
- Collects results from multiple threads into one output stream.

### Top
- Returns only 15 rows.

## Performance

### STATISTICS IO

| Table | Scan Count | Logical Reads |
|---|---:|---:|
| Invoices | 13 | 11,007 |
| StudentProfiles | 13 | 2,343 |
| **Total** | | **13,350** |

- Physical Reads: 0
- Read-ahead Reads: 0

### STATISTICS TIME

- CPU Time: 514 ms
- Elapsed Time: 164 ms

CPU Time is higher than Elapsed Time because SQL Server used parallel execution.

## What Was Different From My Prediction?

- I expected a normal Join, but SQL Server used Adaptive Join.
- I expected a separate Filter operator, but it did not appear as a separate operator.
- I expected Sort, but SQL Server used Top N Sort.
- I did not expect Parallelism, but Gather Streams appeared in the plan.



### Task 7.1 – Optimization Result

I replaced the `YEAR()` and `MONTH()` functions with a date range using `>=` and `<`.

Both queries returned the same 6,928 rows.

- Logical Reads decreased from 4,637 to 78.
- Elapsed Time decreased from 226 ms to 92 ms.
- The optimized query can use the index on `CreatedAtUtc` more efficiently.

**Conclusion:** The optimized query performed fewer logical reads and took less time to execute.


### Task 7.2 – Optimization Result

I replaced `DATEDIFF()` with a direct date range condition on `PaidAtUtc`.

- Logical Reads decreased from 1,879 to 55.
- Elapsed Time decreased from 179 ms to 101 ms.
- The optimized query returned 11,224 rows instead of 25,942.

**Note:** The results are different because the optimized query excludes future payments and uses an exact 30-day time range.

**Conclusion:** The optimized query performed fewer logical reads and took less time, but it does not return exactly the same results as the original query.


### Task 7.3 – Optimization Result

I replaced `LEFT()` with `LIKE N'Abd%'` to search for last names starting with "Abd".

Both queries returned the same 14,780 rows.

- Logical Reads decreased from 5,693 to 204.
- Elapsed Time decreased from 165 ms to 81 ms.
- CPU Time decreased from 110 ms to 46 ms.

**Conclusion:** The optimized query used fewer resources and executed faster while returning the same results.


### Task 7.4 – Optimization Result

I removed the calculation from the `WHERE` condition and changed `Id + 1 = 50001` to `Id = 50000`.

Both queries returned the same 1 row.

- Logical Reads decreased from 130,925 to 4.
- Elapsed Time decreased from 545 ms to 29 ms.
- The optimized query can use the index on `Id` more efficiently.

**Conclusion:** Moving the calculation away from the column greatly improved query performance.


### Task 7.5 – Optimization Result

I created a covering index on `InvoiceNumber` and included `Id`, `TotalAmount`, and `PaidAmount`.

Both queries returned 0 rows.

- Logical Reads decreased from 3,443 to 3.
- Scan Count decreased from 13 to 1.
- Elapsed Time decreased from 39 ms to 24 ms.

**Conclusion:** The covering index reduced logical reads significantly and helped SQL Server retrieve the required columns more efficiently.


### Task 7.6 – Optimization Result

I removed `UPPER()` from the `WHERE` condition and compared `Email` directly with the parameter.

Both queries returned 0 rows.

- Logical Reads decreased from 4,637 to 3.
- Elapsed Time decreased from 111 ms to 0 ms (below the reported precision).
- The optimized query can use the index on `Email` more efficiently.

**Conclusion:** Removing the function from the indexed column significantly reduced logical reads and improved query performance.


### Task 7.7 – Optimization Result

I added `OPTION (RECOMPILE)` to the query so SQL Server can create an execution plan based on the current parameter value.

Both queries returned the same 14,782 rows.

- Logical Reads decreased from 5,693 to 188.
- Elapsed Time decreased from 151 ms to 76 ms.
- CPU Time decreased from 62 ms to 47 ms.

**Conclusion:** Using `OPTION (RECOMPILE)` helped SQL Server choose a more efficient execution plan for the current parameter value.



### فTask 7.8 Additional WHERE Condition Optimization

I used an optional parameter with an `OR` condition to search for an invoice number.

The original query performed a scan, while adding `OPTION (RECOMPILE)` allowed SQL Server to create a better execution plan for the current parameter value.

Both queries returned 0 rows.

- Logical Reads decreased from 11,007 to 3.
- Elapsed Time decreased from 101 ms to 34 ms.
- Scan Count decreased from 13 to 1.

**Conclusion:** `OPTION (RECOMPILE)` improved performance by allowing SQL Server to optimize the query based on the current parameter value.



### Task 8 – When the Estimate Is Wrong

I used the `AuditLogs` table to test a query that sorts one million rows by `OccurredAtUtc`.

The Sort operator spilled data to tempdb:

- Spill Level: 1
- Spilled Threads: 1
- Pages Written: 8,309
- Pages Read: 8,309
- Estimated Rows: 1,000,000
- Actual Rows: 1,020,266

The Sort used all its granted memory, but still needed tempdb to complete the operation.

**Fix:**

I created an index on `OccurredAtUtc DESC` and included `Id` and `ActionCode`.

After creating the index, SQL Server read the rows in the required order without using a separate Sort operator.

**Results:**

- Logical Reads decreased from 445,130 to 4,865.
- CPU Time decreased from 13,390 ms to 563 ms.
- Elapsed Time decreased from 4,749 ms to 3,143 ms.
- The Sort operator and tempdb spill warning disappeared.

**Conclusion:** The index provided the required order directly and removed the expensive Sort operation.



### Task 9 – One of Each

**1. DISTINCT on a column without an index**

I used `DISTINCT` on `ActionCode`, which has no index.

SQL Server used `Hash Match (Aggregate)` to remove duplicate values by using a hash table.

**2. The cheaper alternative**

The alternative is `Stream Aggregate`. It reads sorted data and compares each value with the previous one to remove duplicates.

SQL Server can use it efficiently when the data is already sorted, for example, through a suitable index.

**3. DISTINCT on a unique column**

I used `DISTINCT` on `Id`, which is the Primary Key.

SQL Server used an `Index Scan` because `Id` is already unique, so no additional operator was needed to remove duplicates.





### Task 10 - Numeric IDs vs GUIDs

Numeric IDs (`INT` and `BIGINT`) are smaller and usually provide better index performance. They are a good choice for most applications that use one database.

GUIDs are larger (16 bytes), but they can be generated outside the database and are useful when multiple systems need to create IDs independently.

**Trade-offs:**
- Use `INT` or `BIGINT` for smaller indexes and better storage efficiency.
- Use `GUID` when independent ID generation or distributed systems are important.

