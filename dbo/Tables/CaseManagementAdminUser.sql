CREATE TABLE [dbo].[CaseManagementAdminUser] (
    [AdminUserID]         INT           IDENTITY (1, 1) NOT NULL,
    [UserEmail]           VARCHAR (255) NOT NULL,
    [Password]            VARCHAR (200) NOT NULL,
    [OfficeLocation]      VARCHAR (50)  NULL,
    [RoleID]              INT           NOT NULL,
    [IsActive]            BIT           CONSTRAINT [DF_AdminUser_IsActive] DEFAULT ((1)) NOT NULL,
    [IsRemote]            BIT           CONSTRAINT [DF_AdminUser_IsRemote] DEFAULT ((0)) NOT NULL,
    [DisplayUserName]     VARCHAR (25)  NULL,
    [WorkPhone]           VARCHAR (25)  NULL,
    [Extension]           VARCHAR (5)   NULL,
    [IsCallScriptEnabled] BIT           CONSTRAINT [DF_AdminUser_IsCallScriptEnabled] DEFAULT ((0)) NOT NULL,
    [LocationID]          TINYINT       NOT NULL,
    [CellPhone]           VARCHAR (25)  NULL,
    [ClientID]            TINYINT       NOT NULL,
    [LinkedInProfileUrl]  VARCHAR (500) NULL,
    CONSTRAINT [PK_CaseManagementAdminUser] PRIMARY KEY CLUSTERED ([AdminUserID] ASC) WITH (FILLFACTOR = 90)
);


GO

