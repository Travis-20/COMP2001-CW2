USE CountryTrustTrails;
GO

-- Assign administrator permissions
UPDATE CW2.Profile
SET AccessRole = 'Administrator'
WHERE Email = 'tim@plymouth.ac.uk';

-- Verify user roles
SELECT
    ProfileID,
    Username,
    Email,
    AccessRole
FROM CW2.Profile
ORDER BY ProfileID;
GO