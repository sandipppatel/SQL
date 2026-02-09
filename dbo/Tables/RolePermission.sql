CREATE TABLE [dbo].[RolePermission] (
    [RoleID]       INT              NOT NULL,
    [PermissionID] INT              NOT NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [IsAdd]        BIT              NULL,
    [IsEdit]       BIT              NULL,
    [IsView]       BIT              NULL,
    [IsDelete]     BIT              NULL,
    CONSTRAINT [PK_RolePermission] PRIMARY KEY CLUSTERED ([RoleID] ASC, [PermissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RolePermission_Permission] FOREIGN KEY ([PermissionID]) REFERENCES [dbo].[Permission] ([PermissionID]),
    CONSTRAINT [FK_RolePermission_ReleMaster] FOREIGN KEY ([RoleID]) REFERENCES [dbo].[RoleMaster] ([RoleID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RolePermission_PermissionID]
    ON [dbo].[RolePermission]([PermissionID] ASC)
    INCLUDE([RoleID]) WITH (FILLFACTOR = 90);


GO

