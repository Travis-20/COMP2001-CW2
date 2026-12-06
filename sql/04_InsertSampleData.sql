USE CountryTrustTrails;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Prevent accidental duplicate sample data
    IF EXISTS (SELECT 1 FROM CW2.Profile)
       OR EXISTS (SELECT 1 FROM CW2.Trails)
       OR EXISTS (SELECT 1 FROM CW2.SubscriptionTierConfig)
    BEGIN
        THROW 50001, 'Sample data already exists.', 1;
    END;

    -- 1. Insert user profiles
    INSERT INTO CW2.Profile
    (Username, Email, UserLocation,
     PreferredActivityType, AccessRole)
    VALUES
    ('Grace Hopper', 'grace@plymouth.ac.uk',
     'Devon, UK', 'Hike', 'GeneralUser'),

    ('Tim Berners-Lee', 'tim@plymouth.ac.uk',
     'Oxford, UK', 'Bike', 'GeneralUser'),

    ('Ada Lovelace', 'ada@plymouth.ac.uk',
     'Manchester, UK', 'Run', 'GeneralUser');

    -- 2. Insert demonstration trails
    INSERT INTO CW2.Trails
    (TrailName, TrailLocation, DifficultyRating,
     Description, GeospatialData)
    VALUES
    ('Woodland Walking Trail', 'Devon, UK', 'Easy',
     'A peaceful woodland walking route.',
     'LINESTRING(-3.50 50.70, -3.51 50.71)'),

    ('Countryside Cycling Trail', 'Oxford, UK',
     'Moderate',
     'A scenic countryside cycling route.',
     'LINESTRING(-1.25 51.75, -1.26 51.76)'),

    ('Hillside Running Trail', 'Manchester, UK',
     'Hard',
     'A challenging hillside running route.',
     'LINESTRING(-2.24 53.48, -2.25 53.49)');

    -- 3. Insert subscription tiers
    INSERT INTO CW2.SubscriptionTierConfig
    (SubscriptionTier, DefaultBillingCycleStatus)
    VALUES
    ('Free', 'Active'),
    ('Premium Monthly', 'Active'),
    ('Premium Annual', 'Active');

    -- Retrieve generated profile IDs
    DECLARE @GraceID INT =
        (SELECT ProfileID FROM CW2.Profile
         WHERE Email = 'grace@plymouth.ac.uk');

    DECLARE @TimID INT =
        (SELECT ProfileID FROM CW2.Profile
         WHERE Email = 'tim@plymouth.ac.uk');

    DECLARE @AdaID INT =
        (SELECT ProfileID FROM CW2.Profile
         WHERE Email = 'ada@plymouth.ac.uk');

    -- Retrieve generated trail IDs
    DECLARE @Trail1 INT =
        (SELECT TrailID FROM CW2.Trails
         WHERE TrailName = 'Woodland Walking Trail');

    DECLARE @Trail2 INT =
        (SELECT TrailID FROM CW2.Trails
         WHERE TrailName = 'Countryside Cycling Trail');

    DECLARE @Trail3 INT =
        (SELECT TrailID FROM CW2.Trails
         WHERE TrailName = 'Hillside Running Trail');

    -- 4. Insert activity records
    INSERT INTO CW2.Activity
    (ProfileID, TrailID, ActivityType,
     DurationMinutes, DistanceMiles, DateRecorded)
    VALUES
    (@GraceID, @Trail1, 'Hike', 60, 3.50, '20261125'),
    (@GraceID, @Trail3, 'Hike', 90, 5.20, '20261126'),
    (@TimID, @Trail2, 'Bike', 45, 8.50, '20261127'),
    (@AdaID, @Trail3, 'Run', 40, 4.20, '20261128'),
    (@AdaID, NULL, 'Run', 30, 2.80, '20261129');

    -- 5. Insert reviews
    INSERT INTO CW2.Review
    (ProfileID, TrailID, StarRating, ReviewComment)
    VALUES
    (@GraceID, @Trail1, 5, 'Beautiful walking trail.'),
    (@TimID, @Trail2, 4, 'Enjoyable cycling route.'),
    (@AdaID, @Trail3, 5, 'Excellent running trail.');

    -- 6. Insert recommendations
    INSERT INTO CW2.Recommendations
    (ProfileID, TrailID, ConfidenceScore,
     GeneratedDate)
    VALUES
    (@GraceID, @Trail3, 92.50, GETDATE()),
    (@TimID, @Trail2, 95.00, GETDATE()),
    (@AdaID, @Trail3, 90.00, GETDATE());

    -- 7. Insert payment demonstration records
    INSERT INTO CW2.Payment
    (ProfileID, SubscriptionTier,
     AmountPaid, NextBillingDate)
    VALUES
    (@GraceID, 'Free', 0.00, '20271203'),
    (@TimID, 'Premium Monthly', 5.99, '20270103'),
    (@AdaID, 'Premium Annual', 49.99, '20271203');

    -- 8. Insert saved trails
    INSERT INTO CW2.SavedTrail
    (ProfileID, TrailID)
    VALUES
    (@GraceID, @Trail1),
    (@GraceID, @Trail3),
    (@TimID, @Trail2),
    (@AdaID, @Trail1),
    (@AdaID, @Trail3);

    COMMIT TRANSACTION;

    PRINT 'Sample data inserted successfully.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO

-- Verify sample data
SELECT 'Profile' AS TableName, COUNT(*) AS TotalRecords
FROM CW2.Profile
UNION ALL
SELECT 'Trails', COUNT(*) FROM CW2.Trails
UNION ALL
SELECT 'SubscriptionTierConfig', COUNT(*)
FROM CW2.SubscriptionTierConfig
UNION ALL
SELECT 'Activity', COUNT(*) FROM CW2.Activity
UNION ALL
SELECT 'Review', COUNT(*) FROM CW2.Review
UNION ALL
SELECT 'Recommendations', COUNT(*)
FROM CW2.Recommendations
UNION ALL
SELECT 'Payment', COUNT(*) FROM CW2.Payment
UNION ALL
SELECT 'SavedTrail', COUNT(*) FROM CW2.SavedTrail
UNION ALL
SELECT 'UserProfileAuditLog', COUNT(*)
FROM CW2.UserProfileAuditLog;
GO