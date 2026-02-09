CREATE TABLE [dbo].[EmailToCandidateTxn] (
    [EmailToCandidateTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]    INT              NOT NULL,
    [CandidateID]           INT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmailToCandidateTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmailToClientTxnID]    INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_EmailToCandidateTxn_candidateID] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [fk_EmailToCandidateTxn_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailToCandidateTxn_CandidateID]
    ON [dbo].[EmailToCandidateTxn]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailToCandidateTxn_EmailToCandidateID]
    ON [dbo].[EmailToCandidateTxn]([EmailToCandidateID] DESC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

