CREATE ROLE [ExecuteOnly]
    AUTHORIZATION [db_datareader];


GO

ALTER ROLE [ExecuteOnly] ADD MEMBER [SmartAgent];


GO

