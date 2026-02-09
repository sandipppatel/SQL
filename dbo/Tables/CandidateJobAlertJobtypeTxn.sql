CREATE TABLE [dbo].[CandidateJobAlertJobtypeTxn] (
    [CandidateJobAlertJobtypeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobAlertID]           INT              NOT NULL,
    [JobTypeID]                     INT              NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateJobAlertJobtypeTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateJobAlertJobtypeTxn_CandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID]),
    CONSTRAINT [FK_CandidateJobAlertJobtypeTxn_JobtypeMaster] FOREIGN KEY ([JobTypeID]) REFERENCES [dbo].[JobTypeMaster] ([JobTypeID])
);


GO

