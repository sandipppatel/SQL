CREATE TABLE [dbo].[AppConfig_SPBeforeMigrationBackup] (
    [KeyID]       INT              IDENTITY (1, 1) NOT NULL,
    [KeyText]     VARCHAR (50)     NULL,
    [KeyValue]    VARCHAR (1000)   NULL,
    [CompanyID]   TINYINT          NOT NULL,
    [Description] VARCHAR (1000)   NULL,
    [ClientID]    INT              NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL
);


GO

