CREATE TABLE [dbo].[CompanyWebsite] (
    [CompanyWebsiteID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CompanyWebsiteText] VARCHAR (255)    NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_CompanyWebsite_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CompanyWebsite] PRIMARY KEY CLUSTERED ([CompanyWebsiteID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

