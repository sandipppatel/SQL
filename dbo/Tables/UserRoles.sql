CREATE TABLE [dbo].[UserRoles] (
    [UserID]    INT              NOT NULL,
    [RoleID]    INT              NOT NULL,
    [CompanyID] TINYINT          NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserRoles] PRIMARY KEY CLUSTERED ([UserID] ASC, [RoleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserRoles_RoleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID]),
    CONSTRAINT [FK_UserRoles_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

