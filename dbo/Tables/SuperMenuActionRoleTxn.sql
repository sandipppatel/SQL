CREATE TABLE [dbo].[SuperMenuActionRoleTxn] (
    [SuperMenuActionRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SuperMenuActionTxnID]     INT              NOT NULL,
    [RoleID]                   INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SuperMenuActionRoleTxn] PRIMARY KEY CLUSTERED ([SuperMenuActionRoleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SuperMenuActionRoleTxn_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID]),
    CONSTRAINT [FK_SuperMenuActionRoleTxn_SuperMenuActionTxn] FOREIGN KEY ([SuperMenuActionTxnID]) REFERENCES [dbo].[SuperMenuActionTxn] ([SuperMenuActionTxnID])
);


GO

