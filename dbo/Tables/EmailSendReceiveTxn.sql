CREATE TABLE [dbo].[EmailSendReceiveTxn] (
    [EmailSendReceiveTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailReceiveFromSvcID] INT              NULL,
    [EmailToCandidateTxnID] INT              NULL,
    [EmailStatusID]         INT              NULL,
    [EmailSendRcvTxnDate]   DATETIME         NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmailSendReceiveTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [EmailToClientTxnID]    INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailSendReceiveTxn] PRIMARY KEY CLUSTERED ([EmailSendReceiveTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailSendReceiveTxn_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]),
    CONSTRAINT [FK_EmailSendReceiveTxn_EmailStatusMaster] FOREIGN KEY ([EmailStatusID]) REFERENCES [dbo].[EmailStatusMaster] ([EmailStatusID]),
    CONSTRAINT [FK_EmailSendReceiveTxn_EmailToCandidateTxn] FOREIGN KEY ([EmailToCandidateTxnID]) REFERENCES [dbo].[EmailToCandidateTxn] ([EmailToCandidateTxnID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailSendReceiveTxn_EmailReceiveFromSvcID]
    ON [dbo].[EmailSendReceiveTxn]([EmailReceiveFromSvcID] DESC)
    INCLUDE([EmailStatusID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_EmailSendReceiveTxn_EmailToCandidateID]
    ON [dbo].[EmailSendReceiveTxn]([EmailToCandidateTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

