CREATE TABLE [dbo].[SuperMenuActionTxn] (
    [SuperMenuActionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [MenuID]               INT              NULL,
    [MenuActionID]         INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SuperMenuActionTxn] PRIMARY KEY CLUSTERED ([SuperMenuActionTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

