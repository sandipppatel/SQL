CREATE TABLE [dbo].[EmailReceiveFromSvcFromEmailTxn] (
    [EmailReceiveFromSvcFromEmailTxnID] INT      IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID]             INT      NOT NULL,
    [FromEmailID]                       INT      NOT NULL,
    [IsEmailReceivedByPA]               BIT      NOT NULL,
    [CreatedDate]                       DATETIME NOT NULL,
    CONSTRAINT [PK_EmailReceiveFromSvcFromEmailTxn] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcFromEmailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmailReceiveFromSvcFromEmailTxn_EmailReceiveFromSvcMaster] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]),
    CONSTRAINT [FK_EmailReceiveFromSvcFromEmailTxn_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

