CREATE TABLE [dbo].[QueryRole] (
    [RoleID]    INT              NOT NULL,
    [RoleName]  VARCHAR (100)    NOT NULL,
    [CompanyID] TINYINT          NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

