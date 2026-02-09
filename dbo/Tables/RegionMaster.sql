CREATE TABLE [dbo].[RegionMaster] (
    [RegionID]   TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RegionName] VARCHAR (50)     NOT NULL,
    [CountryID]  INT              NOT NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_RegionMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegionMaster] PRIMARY KEY CLUSTERED ([RegionID] ASC) WITH (FILLFACTOR = 90)
);


GO

