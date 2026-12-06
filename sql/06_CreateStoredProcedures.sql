USE CountryTrustTrails;
GO

-- 1. CREATE PROFILE
CREATE OR ALTER PROCEDURE CW2.sp_CreateProfile
    @Username VARCHAR(50),
    @Email VARCHAR(100),
    @UserLocation VARCHAR(100) = NULL,
    @PreferredActivityType VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Username IS NULL
       OR LTRIM(RTRIM(@Username)) = ''
       OR @Email IS NULL
       OR LTRIM(RTRIM(@Email)) = ''
    BEGIN
        THROW 50001, 'Username and email are required.', 1;
    END;

    INSERT INTO CW2.Profile
    (
        Username,
        Email,
        UserLocation,
        PreferredActivityType
    )
    VALUES
    (
        @Username,
        @Email,
        @UserLocation,
        @PreferredActivityType
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT)
        AS NewProfileID;
END;
GO

-- 2. READ PROFILE
CREATE OR ALTER PROCEDURE CW2.sp_ReadProfile
    @ProfileID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM CW2.vw_UserProfileSummary
    WHERE ProfileID = @ProfileID;
END;
GO

-- 3. UPDATE PROFILE
CREATE OR ALTER PROCEDURE CW2.sp_UpdateProfile
    @ProfileID INT,
    @Username VARCHAR(50),
    @UserLocation VARCHAR(100),
    @PreferredActivityType VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    IF @Username IS NULL
       OR LTRIM(RTRIM(@Username)) = ''
    BEGIN
        THROW 50001, 'Username is required.', 1;
    END;

    UPDATE CW2.Profile
    SET
        Username = @Username,
        UserLocation = @UserLocation,
        PreferredActivityType = @PreferredActivityType
    WHERE ProfileID = @ProfileID;

    IF @@ROWCOUNT = 0
    BEGIN
        THROW 50002, 'Profile not found.', 1;
    END;

    SELECT *
    FROM CW2.vw_UserProfileSummary
    WHERE ProfileID = @ProfileID;
END;
GO

-- 4. DELETE PROFILE
CREATE OR ALTER PROCEDURE CW2.sp_DeleteProfile
    @ProfileID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM CW2.Profile WITH (XLOCK, HOLDLOCK)
            WHERE ProfileID = @ProfileID
        )
        BEGIN
            THROW 50002, 'Profile not found.', 1;
        END;

        -- Delete associated records
        DELETE FROM CW2.SavedTrail
        WHERE ProfileID = @ProfileID;

        DELETE FROM CW2.Activity
        WHERE ProfileID = @ProfileID;

        DELETE FROM CW2.Review
        WHERE ProfileID = @ProfileID;

        DELETE FROM CW2.Recommendations
        WHERE ProfileID = @ProfileID;

        DELETE FROM CW2.Payment
        WHERE ProfileID = @ProfileID;

        -- Audit records are deleted automatically
        -- through ON DELETE CASCADE

        DELETE FROM CW2.Profile
        WHERE ProfileID = @ProfileID;

        COMMIT TRANSACTION;

        SELECT 'Profile deleted successfully.'
            AS Message;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH;
END;
GO

-- Verify all four stored procedures
SELECT
    s.name AS SchemaName,
    p.name AS ProcedureName
FROM sys.procedures AS p
INNER JOIN sys.schemas AS s
    ON p.schema_id = s.schema_id
WHERE s.name = 'CW2'
ORDER BY p.name;
GO