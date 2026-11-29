-- Task 11 — End of Semester Changes

--11.1
UPDATE academic.Courses
SET PassingScore = 65
WHERE DepartmentId = (
    SELECT Id
    FROM academic.Departments
    WHERE Code = 'DSAI'
);



SELECT *
FROM academic.Courses
WHERE DepartmentId = (
    SELECT Id
    FROM academic.Departments
    WHERE Code = 'DSAI'
);


--11.2

UPDATE delivery.Enrollments
SET FinalGrade =
    CASE
        WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END
WHERE FinalScore IS NOT NULL And CompletedAtUtc IS NOT NULL

SELECT *
FROM delivery.Enrollments
WHERE FinalScore IS NOT NULL
  AND CompletedAtUtc IS NOT NULL;



--11.3
DELETE FROM [identity].[Roles]
WHERE Name = 'Teaching Assistant';



--11.4
CREATE TABLE dbo.PaymentStaging
(
    PaymentId INT,
    StudentId INT,
    Amount DECIMAL(10,2)
);

INSERT INTO dbo.PaymentStaging
VALUES
(1, 1, 1000),
(2, 2, 2000),
(3, 3, 3000);

TRUNCATE TABLE dbo.PaymentStaging;
DROP TABLE IF EXISTS dbo.PaymentStaging;