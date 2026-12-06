USE CountryTrustTrails;
GO

IF SCHEMA_ID('CW2') IS NULL
BEGIN
    EXEC('CREATE SCHEMA CW2');
END;
GO

SELECT name AS SchemaName
FROM sys.schemas
WHERE name IN ('CW1', 'CW2')

ORDER BY name;