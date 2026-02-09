CREATE TABLE [dbo].[EmailToCandidateTenantTemplateTxn] (
    [EmailToCandidateID]  INT NULL,
    [TenantTemplateTxnID] INT NULL,
    CONSTRAINT [FK_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    CONSTRAINT [FK_TenantTemplateTxn] FOREIGN KEY ([TenantTemplateTxnID]) REFERENCES [dbo].[TenantTemplateTxn] ([TenantTemplateTxnId])
);


GO

