CREATE TABLE [dbo].[UKRegion] (
    [RegionCode] VARCHAR (150)    NULL,
    [RegionName] VARCHAR (150)    NULL,
    [UKRegionID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([UKRegionID] ASC) WITH (FILLFACTOR = 90)
);


GO

