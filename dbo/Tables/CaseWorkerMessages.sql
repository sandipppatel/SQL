CREATE TABLE [dbo].[CaseWorkerMessages] (
    [CaseWorkerMessagesID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                   INT              NOT NULL,
    [ViaquestNotes]            VARCHAR (MAX)    NULL,
    [ViaquestSummary]          VARCHAR (MAX)    NULL,
    [CaseManagerInterviewDate] DATETIME         NULL,
    [CandidateInterviewDate]   DATETIME         NULL,
    [CreatedBy]                INT              NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF__CaseWorke__Creat__562A98F3] DEFAULT (getdate()) NOT NULL,
    [ProfileStatusID]          INT              NULL,
    [FollowUpDate]             DATETIME         NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_CaseWorkerMessages_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CaseWorkerMessages] PRIMARY KEY CLUSTERED ([CaseWorkerMessagesID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

