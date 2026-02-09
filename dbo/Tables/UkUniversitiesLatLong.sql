CREATE TABLE [dbo].[UkUniversitiesLatLong] (
    [ID]         INT              NOT NULL,
    [University] VARCHAR (MAX)    NULL,
    [PostCode]   NVARCHAR (MAX)   NULL,
    [TownCity]   NVARCHAR (MAX)   NULL,
    [Reigon]     VARCHAR (MAX)    NULL,
    [Latitude]   DECIMAL (9, 6)   NULL,
    [Longitude]  DECIMAL (9, 6)   NULL,
    [STATEName]  NVARCHAR (100)   NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL
);


GO

