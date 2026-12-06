USE CountryTrustTrails;
GO

CREATE OR ALTER VIEW CW2.vw_UserProfileSummary
AS
SELECT
    p.ProfileID,
    p.Username,
    p.Email,
    p.UserLocation,
    p.PreferredActivityType,
    p.AccessRole,

    -- Subscription information
    ISNULL(pay.SubscriptionTier, 'Free')
        AS CurrentSubscriptionTier,

    pay.NextBillingDate,

    -- Activity statistics
    ISNULL(a.TotalActivitiesLogged, 0)
        AS TotalActivitiesLogged,

    ISNULL(a.TotalDistanceMiles, 0)
        AS TotalDistanceMiles,

    ISNULL(a.TotalDurationMinutes, 0)
        AS TotalDurationMinutes,

    -- Review statistics
    ISNULL(r.TotalReviewsWritten, 0)
        AS TotalReviewsWritten,

    -- Saved trail statistics
    ISNULL(st.TotalSavedTrails, 0)
        AS TotalSavedTrails

FROM CW2.Profile AS p

-- Calculate activity statistics
LEFT JOIN (
    SELECT
        ProfileID,
        COUNT(*) AS TotalActivitiesLogged,
        SUM(DistanceMiles) AS TotalDistanceMiles,
        SUM(DurationMinutes) AS TotalDurationMinutes
    FROM CW2.Activity
    GROUP BY ProfileID
) AS a
ON p.ProfileID = a.ProfileID

-- Calculate review statistics
LEFT JOIN (
    SELECT
        ProfileID,
        COUNT(*) AS TotalReviewsWritten
    FROM CW2.Review
    GROUP BY ProfileID
) AS r
ON p.ProfileID = r.ProfileID

-- Calculate saved trail statistics
LEFT JOIN (
    SELECT
        ProfileID,
        COUNT(*) AS TotalSavedTrails
    FROM CW2.SavedTrail
    GROUP BY ProfileID
) AS st
ON p.ProfileID = st.ProfileID

-- Retrieve latest scheduled subscription record
OUTER APPLY (
    SELECT TOP 1
        SubscriptionTier,
        NextBillingDate
    FROM CW2.Payment
    WHERE ProfileID = p.ProfileID
    ORDER BY NextBillingDate DESC, PaymentID DESC
) AS pay;
GO

-- Test the profile summary view
SELECT *
FROM CW2.vw_UserProfileSummary
ORDER BY ProfileID;
GO