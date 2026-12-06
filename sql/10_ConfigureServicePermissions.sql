USE CountryTrustTrails;
GO

-- Allow access to required profile information
GRANT SELECT ON OBJECT::CW2.Profile
TO [profile_service_user];

GRANT SELECT ON OBJECT::CW2.SavedTrail
TO [profile_service_user];

GRANT SELECT ON OBJECT::CW2.Trails
TO [profile_service_user];

-- Allow execution of CRUD stored procedures
GRANT EXECUTE ON OBJECT::CW2.sp_CreateProfile
TO [profile_service_user];

GRANT EXECUTE ON OBJECT::CW2.sp_ReadProfile
TO [profile_service_user];

GRANT EXECUTE ON OBJECT::CW2.sp_UpdateProfile
TO [profile_service_user];

GRANT EXECUTE ON OBJECT::CW2.sp_DeleteProfile
TO [profile_service_user];
GO