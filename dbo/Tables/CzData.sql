CREATE TABLE [dbo].[CzData] (
    [ID]         INT              NOT NULL,
    [CityName]   NVARCHAR (250)   NULL,
    [StateName]  NVARCHAR (250)   NULL,
    [PostalCode] NVARCHAR (25)    NULL,
    [Latitude]   REAL             NULL,
    [Longitude]  REAL             NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL
);


GO

