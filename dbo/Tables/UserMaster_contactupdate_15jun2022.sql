CREATE TABLE [dbo].[UserMaster_contactupdate_15jun2022] (
    [UserID]              INT              NOT NULL,
    [UserEmail]           VARCHAR (255)    NOT NULL,
    [Password]            NVARCHAR (100)   NOT NULL,
    [OfficeLocation]      VARCHAR (50)     NULL,
    [RoleID]              INT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [IsRemote]            BIT              NOT NULL,
    [DisplayUserName]     VARCHAR (50)     NULL,
    [WorkPhone]           VARCHAR (25)     NULL,
    [Extension]           VARCHAR (5)      NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [IsCallScriptEnabled] BIT              NOT NULL,
    [LocationID]          TINYINT          NOT NULL,
    [CellPhone]           VARCHAR (25)     NULL,
    [LinkedInProfileUrl]  VARCHAR (500)    NULL,
    [IsTwoStepEnable]     BIT              NULL,
    [ID]                  INT              NULL,
    [Name]                VARCHAR (255)    NULL,
    [Email]               VARCHAR (255)    NULL,
    [phone]               VARCHAR (25)     NULL,
    [UnknID]              INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

