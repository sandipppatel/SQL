CREATE TABLE [dbo].[JobSearchPriorityMaster] (
    [JobSearchPriorityID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobSearchPriorityText] VARCHAR (100)    NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_JobSearchPriorityMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobSearchPriorityMaster] PRIMARY KEY CLUSTERED ([JobSearchPriorityID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

