CREATE TABLE [dbo].[UserMaster08272020] (
    [UserID]              INT              IDENTITY (1, 1) NOT NULL,
    [UserEmail]           VARCHAR (255)    NOT NULL,
    [Password]            NVARCHAR (100)   NOT NULL,
    [OfficeLocation]      VARCHAR (50)     NULL,
    [RoleID]              INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [IsRemote]            BIT              NOT NULL,
    [DisplayUserName]     VARCHAR (25)     NULL,
    [WorkPhone]           VARCHAR (25)     NULL,
    [Extension]           VARCHAR (5)      NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [IsCallScriptEnabled] BIT              NOT NULL,
    [LocationID]          TINYINT          NOT NULL,
    [CellPhone]           VARCHAR (25)     NULL,
    [LinkedInProfileUrl]  VARCHAR (500)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

