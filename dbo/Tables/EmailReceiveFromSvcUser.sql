CREATE TABLE [dbo].[EmailReceiveFromSvcUser] (
    [EmailReceiveFromSvcFromEmailTxnID] INT      NOT NULL,
    [EmailReceiveFromSvcID]             INT      NOT NULL,
    [FromEmailID]                       INT      NULL,
    [IsEmailReceivedByPA]               BIT      NULL,
    [CreatedDate]                       DATETIME NULL,
    CONSTRAINT [PK_EmailReceiveFromSvcUser] PRIMARY KEY CLUSTERED ([EmailReceiveFromSvcFromEmailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_EmailReceiveFromSvcUser_EmailReceiveFromSvcMaster1] FOREIGN KEY ([EmailReceiveFromSvcID]) REFERENCES [dbo].[EmailReceiveFromSvcMaster] ([EmailReceiveFromSvcID]),
    CONSTRAINT [FK_EmailReceiveFromSvcUser_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

