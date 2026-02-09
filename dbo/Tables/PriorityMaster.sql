CREATE TABLE [dbo].[PriorityMaster] (
    [PriorityID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [PriorityText] VARCHAR (100)    NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_PriorityMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AssessmentPriority] PRIMARY KEY CLUSTERED ([PriorityID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

