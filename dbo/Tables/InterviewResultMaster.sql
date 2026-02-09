CREATE TABLE [dbo].[InterviewResultMaster] (
    [InterviewResultID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewResultText] VARCHAR (100)    NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InterviewResultMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewResult] PRIMARY KEY CLUSTERED ([InterviewResultID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

