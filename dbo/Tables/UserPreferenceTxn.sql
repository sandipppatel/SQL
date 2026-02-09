CREATE TABLE [dbo].[UserPreferenceTxn] (
    [UserPreferenceTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]              INT              NOT NULL,
    [KeyText]             VARCHAR (50)     NOT NULL,
    [ValueText]           VARCHAR (100)    NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserPreferenceTxn] PRIMARY KEY CLUSTERED ([UserPreferenceTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserPreferenceTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

