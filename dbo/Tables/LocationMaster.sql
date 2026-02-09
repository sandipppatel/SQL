CREATE TABLE [dbo].[LocationMaster] (
    [LocationId]   TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [LocationName] VARCHAR (25)     NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_LocationMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [CountryID]    INT              NULL,
    CONSTRAINT [PK_LocationMaster] PRIMARY KEY CLUSTERED ([LocationId] ASC) WITH (FILLFACTOR = 90)
);


GO

