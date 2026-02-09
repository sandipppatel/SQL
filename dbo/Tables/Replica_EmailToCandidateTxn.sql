CREATE TABLE [dbo].[Replica_EmailToCandidateTxn] (
    [EmailToCandidateTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailToCandidateID]    INT              NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_Replica_EmailToCandidateTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmailToClientTxnID]    INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToCandidateTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_Replica_EmailToCandidateTxn_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[Replica_EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE
);


GO

CREATE NONCLUSTERED INDEX [IX_Replica_EmailToCandidateTxn_EmailToCandidateID]
    ON [dbo].[Replica_EmailToCandidateTxn]([EmailToCandidateID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

