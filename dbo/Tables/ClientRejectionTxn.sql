CREATE TABLE [dbo].[ClientRejectionTxn] (
    [ClientRejectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientStatusTxnID]    INT              NOT NULL,
    [ClientRejectionID]    INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientRejectionTxn] PRIMARY KEY CLUSTERED ([ClientRejectionTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientRejectionTxn_ClientRejectionMaster] FOREIGN KEY ([ClientRejectionID]) REFERENCES [dbo].[ClientRejectionMaster] ([ClientRejectionID]),
    CONSTRAINT [FK_ClientRejectionTxn_ClientStatusTxn] FOREIGN KEY ([ClientStatusTxnID]) REFERENCES [dbo].[ClientStatusTxn] ([ClientStatusTxnId])
);


GO

