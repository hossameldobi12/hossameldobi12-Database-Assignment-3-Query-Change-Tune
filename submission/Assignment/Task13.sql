--Task 13 — The Nightly Website Sync


CREATE TABLE dbo.WebsiteCourses
(
    CourseId INT PRIMARY KEY,
    Code VARCHAR(30) NOT NULL,
    Title NVARCHAR(400) NOT NULL,
    CreditHours DECIMAL(4,2) NOT NULL,
    IsVisible BIT NOT NULL
);


MERGE dbo.WebsiteCourses AS Target
USING academic.Courses AS Source
ON Target.CourseId = Source.Id

WHEN MATCHED AND
(
    (Source.IsActive = 0 AND Target.IsVisible = 1)

    OR

    (Source.IsActive = 1 AND
    (
        Target.Code <> Source.Code
        OR Target.Title <> Source.Title
        OR Target.CreditHours <> Source.CreditHours
        OR Target.IsVisible = 0
    ))
)
THEN
    UPDATE SET
        Code = CASE
                   WHEN Source.IsActive = 1
                   THEN Source.Code
                   ELSE Target.Code
               END,
        Title = CASE
                    WHEN Source.IsActive = 1
                    THEN Source.Title
                    ELSE Target.Title
                END,
        CreditHours = CASE
                          WHEN Source.IsActive = 1
                          THEN Source.CreditHours
                          ELSE Target.CreditHours
                      END,
        IsVisible = Source.IsActive

WHEN NOT MATCHED BY TARGET AND Source.IsActive = 1
THEN
    INSERT (CourseId, Code, Title, CreditHours, IsVisible)
    VALUES (Source.Id, Source.Code, Source.Title, Source.CreditHours, 1)

WHEN NOT MATCHED BY SOURCE AND Target.IsVisible = 1
THEN
    UPDATE SET IsVisible = 0

OUTPUT
    $action AS ActionType,
    INSERTED.CourseId AS NewCourseId,
    DELETED.CourseId AS OldCourseId;


UPDATE academic.Courses
SET Title = 'Operating Systems Advanced'
WHERE Id = 7;


SELECT Title
FROM dbo.WebsiteCourses
WHERE CourseId = 7;

UPDATE academic.Courses
SET IsActive = 0
WHERE Id = 8;


SELECT
    CourseId,
    Title,
    IsVisible
FROM dbo.WebsiteCourses
WHERE CourseId = 8;