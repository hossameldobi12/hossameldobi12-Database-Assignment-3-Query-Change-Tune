--Task 12 — The Auditors Are Coming

--12.1

CREATE TABLE academic.PassMarkHistory
(
    CourseId INT,
    OldPassMark INT,
    NewPassMark INT,
    ChangedAt DATETIME2,
    ChangedBy NVARCHAR(100)
);

UPDATE academic.Courses
SET PassingScore = 70
OUTPUT 
  inserted.ID ,
  deleted.PassingScore,
  inserted.PassingScore,
  SYSDATETIME(),
  'Hossam'
into academic.PassMarkHistory
WHERE Code = 'CS101'

select * from academic.PassMarkHistory


--12.2

SELECT *
INTO communication.AnnouncementsArchive
FROM communication.Announcements
WHERE 1 = 0;


DELETE FROM communication.Announcements
OUTPUT 
deleted.SectionId,
deleted.Title,
deleted.Body,
deleted.PublishedAtUtc,
deleted.ExpiresAtUtc,
deleted.CreatedByUserId,
deleted.CreatedAtUtc,
deleted.UpdatedAtUtc,
deleted.Status
INTO communication.AnnouncementsArchive
WHERE ExpiresAtUtc < DATEADD(MONTH, -6, GETUTCDATE());


select * from communication.AnnouncementsArchive