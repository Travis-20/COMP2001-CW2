USE CountryTrustTrails;
GO

-- Create the audit trigger
CREATE OR ALTER TRIGGER CW2.trg_LogNewUserAddition
ON CW2.Profile
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CW2.UserProfileAuditLog
    (
        ProfileID,
        Username,
        TimestampAdded
    )
    SELECT
        ProfileID,
        Username,
        SYSUTCDATETIME()
    FROM inserted;
END;
GO

-- Verify the trigger
SELECT
    s.name AS SchemaName,
    tr.name AS TriggerName,
    t.name AS TableName,
    tr.is_disabled AS IsDisabled
FROM sys.triggers AS tr
INNER JOIN sys.tables AS t
    ON tr.parent_id = t.object_id
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name = 'CW2';
GO

-- Display existing audit records
SELECT *
FROM CW2.UserProfileAuditLog;
GO