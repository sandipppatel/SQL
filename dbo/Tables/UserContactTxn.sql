CREATE TABLE [dbo].[UserContactTxn] (
    [UserContactTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [AddressID]        INT              NOT NULL,
    [UserID]           INT              NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserContactTxn] PRIMARY KEY CLUSTERED ([UserContactTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserContactTxn_AddressMaster] FOREIGN KEY ([AddressID]) REFERENCES [dbo].[AddressMaster] ([AddressID]),
    CONSTRAINT [FK_UserContactTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

