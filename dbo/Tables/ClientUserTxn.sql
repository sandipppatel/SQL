CREATE TABLE [dbo].[ClientUserTxn] (
    [ClientUserTxnID]       INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]              INT              NOT NULL,
    [UserID]                INT              NOT NULL,
    [ClientHiringManagerID] INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientUserTxn] PRIMARY KEY CLUSTERED ([ClientUserTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientUserTxn_ClientHiringManagerMaster] FOREIGN KEY ([ClientHiringManagerID]) REFERENCES [dbo].[ClientHiringManagerMaster] ([ClientHiringManagerID]),
    CONSTRAINT [FK_ClientUserTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientUserTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID]
    ON [dbo].[ClientUserTxn]([UserID] ASC)
    INCLUDE([ClientID]) WITH (FILLFACTOR = 90);


GO

