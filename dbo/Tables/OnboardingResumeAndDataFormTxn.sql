CREATE TABLE [dbo].[OnboardingResumeAndDataFormTxn] (
    [SelectionID]        INT              NOT NULL,
    [EmailToCandidateID] INT              NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_OnboardingResumeAndDataFormTxn_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    CONSTRAINT [FK_OnboardingResumeAndDataFormTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

