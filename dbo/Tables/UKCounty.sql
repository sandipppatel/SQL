CREATE TABLE [dbo].[UKCounty] (
    [CountyCode] VARCHAR (150)    NULL,
    [CountyName] VARCHAR (150)    NULL,
    [UKCountyID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([UKCountyID] ASC) WITH (FILLFACTOR = 90)
);


GO

