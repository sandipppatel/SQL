CREATE TABLE [dbo].[SuperMenuTxn] (
    [SuperMenuTxnID]       INT              IDENTITY (1, 1) NOT NULL,
    [SuperMenuActionTxnID] INT              NOT NULL,
    [PermissionID]         INT              NOT NULL,
    [CompanyID]            TINYINT          NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SuperMenuTxn] PRIMARY KEY CLUSTERED ([SuperMenuTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SuperMenuTxn_SuperMenuActionTxn] FOREIGN KEY ([SuperMenuActionTxnID]) REFERENCES [dbo].[SuperMenuActionTxn] ([SuperMenuActionTxnID])
);


GO

