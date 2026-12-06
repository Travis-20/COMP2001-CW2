USE CountryTrustTrails;
GO

-- Create the CW2 Profile table
CREATE TABLE CW2.Profile (
    ProfileID INT IDENTITY(1,1) NOT NULL,
    Username VARCHAR(50) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    UserLocation VARCHAR(100) NULL,
    PreferredActivityType VARCHAR(20) NULL,
    AccessRole VARCHAR(20) NOT NULL
        DEFAULT 'GeneralUser',

    CONSTRAINT PK_Profile
        PRIMARY KEY (ProfileID),

    CONSTRAINT UQ_Profile_Username
        UNIQUE (Username),

    CONSTRAINT UQ_Profile_Email
        UNIQUE (Email),

    CONSTRAINT CK_Profile_AccessRole
        CHECK (AccessRole IN (
            'GeneralUser', 'Administrator'
        )),

    CONSTRAINT CK_Profile_ActivityType
        CHECK (PreferredActivityType IN (
            'Hike', 'Run', 'Bike'
        ))
);
GO

-- Verify the table structure
EXEC sp_help 'CW2.Profile';
GO