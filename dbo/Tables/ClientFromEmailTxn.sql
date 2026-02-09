CREATE TABLE [dbo].[ClientFromEmailTxn] (
    [ClientFromEmailTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [FromEmailID]          INT              NOT NULL,
    [ClientID]             INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientFromEmailTxn] PRIMARY KEY CLUSTERED ([ClientFromEmailTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientFromEmailTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientFromEmailTxn_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

