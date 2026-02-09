CREATE TABLE [dbo].[SuperMenuActionUserTxn] (
    [SuperMenuActionUserTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SuperMenuActionTxnID]     INT              NOT NULL,
    [UserID]                   INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SuperMenuActionUserTxn] PRIMARY KEY CLUSTERED ([SuperMenuActionUserTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

