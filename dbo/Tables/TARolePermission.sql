CREATE TABLE [dbo].[TARolePermission] (
    [RoleID]       INT              NOT NULL,
    [PermissionID] INT              NOT NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [IsAdd]        BIT              NULL,
    [IsEdit]       BIT              NULL,
    [IsView]       BIT              NULL,
    [IsDelete]     BIT              NULL
);


GO

