CREATE TABLE [dbo].[NotificationSetting] (
    [NotificationSettingID] TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [NotificationOpenUrl]   VARCHAR (500)    NULL,
    [MessageBody]           VARCHAR (500)    NULL,
    [MessageTitle]          VARCHAR (500)    NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_NotificationSetting_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NotificationSetting] PRIMARY KEY CLUSTERED ([NotificationSettingID] ASC) WITH (FILLFACTOR = 90)
);


GO

