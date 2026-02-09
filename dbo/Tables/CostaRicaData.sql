CREATE TABLE [dbo].[CostaRicaData] (
    [RegionID]    FLOAT (53)       NULL,
    [RegionName]  NVARCHAR (255)   NULL,
    [StateID]     NVARCHAR (255)   NULL,
    [StateNAme]   NVARCHAR (255)   NULL,
    [City]        NVARCHAR (255)   NULL,
    [Postal Code] FLOAT (53)       NULL,
    [Lat ]        FLOAT (53)       NULL,
    [Long]        FLOAT (53)       NULL,
    [Time zone]   FLOAT (53)       NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

