CREATE TABLE [dbo].[CandidateJobSearchPriority] (
    [CandidateJobSearchPriorityID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobSearchPriorityID]          INT              NOT NULL,
    [CandidateID]                  INT              NOT NULL,
    [CompanyID]                    TINYINT          CONSTRAINT [DF_CandidateJobSearchPriority_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateJobSearchPriority] PRIMARY KEY CLUSTERED ([CandidateJobSearchPriorityID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateJobSearchPriority_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateJobSearchPriority_JobSearchPriorityMaster] FOREIGN KEY ([JobSearchPriorityID]) REFERENCES [dbo].[JobSearchPriorityMaster] ([JobSearchPriorityID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateJobSearchPriority_CandidateID]
    ON [dbo].[CandidateJobSearchPriority]([CandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

