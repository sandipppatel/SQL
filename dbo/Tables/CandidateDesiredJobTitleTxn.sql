CREATE TABLE [dbo].[CandidateDesiredJobTitleTxn] (
    [CandidateDesiredJobTitleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                   INT              NOT NULL,
    [JobTitleID]                    INT              NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateDesiredJobTitleTxn] PRIMARY KEY CLUSTERED ([CandidateDesiredJobTitleTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateDesiredJobTitleTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateDesiredJobTitleTxn_JobTitleMaster] FOREIGN KEY ([JobTitleID]) REFERENCES [dbo].[JobTitleMaster] ([JobTitleID])
);


GO

