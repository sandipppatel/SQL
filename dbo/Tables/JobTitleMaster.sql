CREATE TABLE [dbo].[JobTitleMaster] (
    [JobTitleID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobTitleText] VARCHAR (200)    NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_JobTitleMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobTitleMaster] PRIMARY KEY CLUSTERED ([JobTitleID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_JobTitleMaster_JobTitleText]
    ON [dbo].[JobTitleMaster]([JobTitleText] ASC)
    INCLUDE([JobTitleID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE FULLTEXT INDEX ON [dbo].[JobTitleMaster]
    ([JobTitleText] LANGUAGE 1033)
    KEY INDEX [PK_JobTitleMaster]
    ON [JobTitleMasterCatalog]
    WITH STOPLIST OFF;


GO

