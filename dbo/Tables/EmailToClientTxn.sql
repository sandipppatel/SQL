CREATE TABLE [dbo].[EmailToClientTxn] (
    [EmailToClientTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToCandidateID] INT              NOT NULL,
    [ClientID]           INT              NOT NULL,
    [UserID]             INT              NOT NULL,
    [CompanyID]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([EmailToClientTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_EmailToClientTxn_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

