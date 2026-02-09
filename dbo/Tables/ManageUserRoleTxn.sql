CREATE TABLE [dbo].[ManageUserRoleTxn] (
    [ManageUserRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]              INT              NOT NULL,
    [RoleID]              INT              NOT NULL,
    [ClientID]            INT              NULL,
    [CompanyID]           INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ManageUserRoleTxn] PRIMARY KEY CLUSTERED ([ManageUserRoleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ManageUserRoleTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ManageUserRoleTxn_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID]),
    CONSTRAINT [FK_ManageUserRoleTxn_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID]),
    CONSTRAINT [FK_ManageUserRoleTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

