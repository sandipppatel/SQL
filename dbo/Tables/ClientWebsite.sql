CREATE TABLE [dbo].[ClientWebsite] (
    [ClientWebsiteID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientWebsiteText] VARCHAR (100)    NOT NULL,
    [ClientID]          INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_ClientWebsite_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientWebsite] PRIMARY KEY CLUSTERED ([ClientWebsiteID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientWebsite_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

