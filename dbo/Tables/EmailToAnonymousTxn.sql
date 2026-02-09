CREATE TABLE [dbo].[EmailToAnonymousTxn] (
    [EmailToAnonymousTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToCandidateID]    INT              NOT NULL,
    [TxnID]                 INT              NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailToAnonymousTxn] PRIMARY KEY CLUSTERED ([EmailToAnonymousTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmailToAnonymousTxn_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID])
);


GO

