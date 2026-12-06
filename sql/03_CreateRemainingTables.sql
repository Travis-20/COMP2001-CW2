USE CountryTrustTrails;
GO

-- 1. Create Trails table
CREATE TABLE CW2.Trails (
    TrailID INT IDENTITY(1,1) NOT NULL,
    TrailName VARCHAR(150) NOT NULL,
    TrailLocation VARCHAR(100) NOT NULL,
    DifficultyRating VARCHAR(20) NOT NULL,
    Description VARCHAR(MAX) NULL,
    GeospatialData VARCHAR(MAX) NOT NULL,

    CONSTRAINT PK_Trails
        PRIMARY KEY (TrailID),

    CONSTRAINT CK_Trails_Difficulty
        CHECK (DifficultyRating IN (
            'Easy', 'Moderate', 'Hard'
        ))
);
GO

-- 2. Create SubscriptionTierConfig table
CREATE TABLE CW2.SubscriptionTierConfig (
    SubscriptionTier VARCHAR(30) NOT NULL,
    DefaultBillingCycleStatus VARCHAR(20) NOT NULL,

    CONSTRAINT PK_SubscriptionTierConfig
        PRIMARY KEY (SubscriptionTier)
);
GO

-- 3. Create Activity table
CREATE TABLE CW2.Activity (
    ActivityID INT IDENTITY(1,1) NOT NULL,
    ProfileID INT NOT NULL,
    TrailID INT NULL,
    ActivityType VARCHAR(20) NOT NULL,
    DurationMinutes INT NOT NULL,
    DistanceMiles DECIMAL(5,2) NOT NULL,
    DateRecorded DATETIME NOT NULL,

    CONSTRAINT PK_Activity
        PRIMARY KEY (ActivityID),

    CONSTRAINT FK_Activity_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID),

    CONSTRAINT FK_Activity_Trails
        FOREIGN KEY (TrailID)
        REFERENCES CW2.Trails(TrailID),

    CONSTRAINT CK_Activity_Type
        CHECK (ActivityType IN (
            'Hike', 'Run', 'Bike'
        )),

    CONSTRAINT CK_Activity_Duration
        CHECK (DurationMinutes > 0),

    CONSTRAINT CK_Activity_Distance
        CHECK (DistanceMiles > 0)
);
GO

-- 4. Create Review table
CREATE TABLE CW2.Review (
    ReviewID INT IDENTITY(1,1) NOT NULL,
    ProfileID INT NOT NULL,
    TrailID INT NOT NULL,
    StarRating INT NOT NULL,
    ReviewComment VARCHAR(MAX) NULL,
    DatePosted DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT PK_Review
        PRIMARY KEY (ReviewID),

    CONSTRAINT FK_Review_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID),

    CONSTRAINT FK_Review_Trails
        FOREIGN KEY (TrailID)
        REFERENCES CW2.Trails(TrailID),

    CONSTRAINT CK_Review_Rating
        CHECK (StarRating BETWEEN 1 AND 5),

    CONSTRAINT UQ_Profile_Trail_Review
        UNIQUE (ProfileID, TrailID)
);
GO

-- 5. Create Recommendations table
CREATE TABLE CW2.Recommendations (
    RecommendationID INT IDENTITY(1,1) NOT NULL,
    ProfileID INT NOT NULL,
    TrailID INT NOT NULL,
    ConfidenceScore DECIMAL(5,2) NOT NULL,
    GeneratedDate DATETIME NOT NULL,

    CONSTRAINT PK_Recommendations
        PRIMARY KEY (RecommendationID),

    CONSTRAINT FK_Recommendations_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID),

    CONSTRAINT FK_Recommendations_Trails
        FOREIGN KEY (TrailID)
        REFERENCES CW2.Trails(TrailID),

    CONSTRAINT CK_Recommendation_Confidence
        CHECK (ConfidenceScore BETWEEN 0 AND 100)
);
GO

-- 6. Create Payment table
CREATE TABLE CW2.Payment (
    PaymentID INT IDENTITY(1,1) NOT NULL,
    ProfileID INT NOT NULL,
    SubscriptionTier VARCHAR(30) NOT NULL,
    AmountPaid DECIMAL(6,2) NOT NULL,
    NextBillingDate DATE NOT NULL,

    CONSTRAINT PK_Payment
        PRIMARY KEY (PaymentID),

    CONSTRAINT FK_Payment_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID),

    CONSTRAINT FK_Payment_SubscriptionTier
        FOREIGN KEY (SubscriptionTier)
        REFERENCES CW2.SubscriptionTierConfig(
            SubscriptionTier
        ),

    CONSTRAINT CK_Payment_Amount
        CHECK (AmountPaid >= 0)
);
GO

-- 7. Create SavedTrail table
CREATE TABLE CW2.SavedTrail (
    ProfileID INT NOT NULL,
    TrailID INT NOT NULL,
    SavedAt DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_SavedTrail
        PRIMARY KEY (ProfileID, TrailID),

    CONSTRAINT FK_SavedTrail_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID),

    CONSTRAINT FK_SavedTrail_Trails
        FOREIGN KEY (TrailID)
        REFERENCES CW2.Trails(TrailID)
);
GO

-- 8. Create UserProfileAuditLog table
CREATE TABLE CW2.UserProfileAuditLog (
    LogID INT IDENTITY(1,1) NOT NULL,
    ProfileID INT NOT NULL,
    Username VARCHAR(50) NOT NULL,
    TimestampAdded DATETIME2 NOT NULL
        DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_UserProfileAuditLog
        PRIMARY KEY (LogID),

    CONSTRAINT FK_AuditLog_Profile
        FOREIGN KEY (ProfileID)
        REFERENCES CW2.Profile(ProfileID)
        ON DELETE CASCADE
);
GO

-- Verify all CW2 tables
SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables AS t
INNER JOIN sys.schemas AS s
    ON t.schema_id = s.schema_id
WHERE s.name = 'CW2'
ORDER BY t.name;
GO