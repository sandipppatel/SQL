CREATE TABLE [dbo].[DevRolePermission] (
    [RoleID]       INT              NOT NULL,
    [PermissionID] INT              NOT NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DevRolePermission] PRIMARY KEY CLUSTERED ([RoleID] ASC, [PermissionID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON)
);


GO

