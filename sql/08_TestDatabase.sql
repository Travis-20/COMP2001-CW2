USE CountryTrustTrails;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 1. Create a temporary test profile
    EXEC CW2.sp_CreateProfile
        @Username = 'Dependency Test User',
        @Email = 'dependencytest@example.com',
        @UserLocation = 'London, UK',
        @PreferredActivityType = 'Hike';

    DECLARE @TestID INT = (
        SELECT ProfileID
        FROM CW2.Profile

        WHERE Email = 'dependencytest@example.com'
    );

    DECLARE @TrailID INT = (
        SELECT MIN(TrailID)
        FROM CW2.Trails
    );

    -- 2. Create associated activity
    INSERT INTO CW2.Activity
    (ProfileID, TrailID, ActivityType,
     DurationMinutes, DistanceMiles, DateRecorded)
    VALUES
    (@TestID, @TrailID, 'Hike', 60, 3.50, GETDATE());

    -- 3. Create associated review
    INSERT INTO CW2.Review
    (ProfileID, TrailID, StarRating, ReviewComment)
    VALUES
    (@TestID, @TrailID, 5, 'Temporary test review.');

    -- 4. Create associated recommendation
    INSERT INTO CW2.Recommendations
    (ProfileID, TrailID, ConfidenceScore, GeneratedDate)
    VALUES
    (@TestID, @TrailID, 90.00, GETDATE());

    -- 5. Create associated payment
    INSERT INTO CW2.Payment
    (ProfileID, SubscriptionTier,
     AmountPaid, NextBillingDate)
    VALUES
    (@TestID, 'Free', 0.00, '20271203');

    -- 6. Create associated saved trail
    INSERT INTO CW2.SavedTrail
    (ProfileID, TrailID)
    VALUES
    (@TestID, @TrailID);

    -- 7. Verify records before deletion
    SELECT
        'BEFORE DELETE' AS TestStage,
        (SELECT COUNT(*) FROM CW2.Profile
         WHERE ProfileID = @TestID) AS Profiles,
        (SELECT COUNT(*) FROM CW2.Activity
         WHERE ProfileID = @TestID) AS Activities,
        (SELECT COUNT(*) FROM CW2.Review
         WHERE ProfileID = @TestID) AS Reviews,
        (SELECT COUNT(*) FROM CW2.Recommendations
         WHERE ProfileID = @TestID) AS Recommendations,
        (SELECT COUNT(*) FROM CW2.Payment
         WHERE ProfileID = @TestID) AS Payments,
        (SELECT COUNT(*) FROM CW2.SavedTrail
         WHERE ProfileID = @TestID) AS SavedTrails,
        (SELECT COUNT(*) FROM CW2.UserProfileAuditLog
         WHERE ProfileID = @TestID) AS AuditLogs;

    -- 8. Execute DELETE stored procedure
    EXEC CW2.sp_DeleteProfile
        @ProfileID = @TestID;

    -- 9. Verify records after deletion
    SELECT
        'AFTER DELETE' AS TestStage,
        (SELECT COUNT(*) FROM CW2.Profile
         WHERE ProfileID = @TestID) AS Profiles,
        (SELECT COUNT(*) FROM CW2.Activity
         WHERE ProfileID = @TestID) AS Activities,
        (SELECT COUNT(*) FROM CW2.Review
         WHERE ProfileID = @TestID) AS Reviews,
        (SELECT COUNT(*) FROM CW2.Recommendations
         WHERE ProfileID = @TestID) AS Recommendations,
        (SELECT COUNT(*) FROM CW2.Payment
         WHERE ProfileID = @TestID) AS Payments,
        (SELECT COUNT(*) FROM CW2.SavedTrail
         WHERE ProfileID = @TestID) AS SavedTrails,
        (SELECT COUNT(*) FROM CW2.UserProfileAuditLog
         WHERE ProfileID = @TestID) AS AuditLogs;

    -- Restore database to its original state
    ROLLBACK TRANSACTION;

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO

-- 10. Verify original profiles remain
SELECT *
FROM CW2.Profile
ORDER BY ProfileID;
GO