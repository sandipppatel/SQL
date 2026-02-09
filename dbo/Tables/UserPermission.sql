CREATE TABLE [dbo].[UserPermission] (
    [UserID]       INT              NOT NULL,
    [PermissionID] INT              NOT NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [IsAdd]        BIT              NULL,
    [IsEdit]       BIT              NULL,
    [Isview]       BIT              NULL,
    [IsDelete]     BIT              NULL,
    CONSTRAINT [PK_UserRole] PRIMARY KEY CLUSTERED ([UserID] ASC, [PermissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserRole_Permission] FOREIGN KEY ([PermissionID]) REFERENCES [dbo].[Permission] ([PermissionID]),
    CONSTRAINT [FK_UserRole_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

