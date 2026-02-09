CREATE TABLE [dbo].[TAPermission] (
    [PermissionID]          INT              NOT NULL,
    [PermissionDescription] VARCHAR (100)    NOT NULL,
    [WebArea]               VARCHAR (50)     NOT NULL,
    [MenuID]                INT              NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [IsActive]              BIT              NULL
);


GO

