CREATE TABLE [dbo].[CandidateJobAlertCategoryTxn] (
    [CandidateJobAlertCategoryTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateJobAlertID]            INT              NOT NULL,
    [CategoryID]                     INT              NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateJobAlertCategoryTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateJobAlertCategoryTxnCandidateJobAlert] FOREIGN KEY ([CandidateJobAlertID]) REFERENCES [dbo].[CandidateJobAlert] ([CandidateJobAlertID])
);


GO

