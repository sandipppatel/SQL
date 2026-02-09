CREATE TABLE [dbo].[TAUserPermission] (
    [UserID]       INT              NOT NULL,
    [PermissionID] INT              NOT NULL,
    [CompanyID]    TINYINT          NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    [IsAdd]        BIT              NULL,
    [IsEdit]       BIT              NULL,
    [Isview]       BIT              NULL,
    [IsDelete]     BIT              NULL
);


GO

