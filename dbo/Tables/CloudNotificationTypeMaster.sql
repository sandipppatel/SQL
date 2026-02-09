CREATE TABLE [dbo].[CloudNotificationTypeMaster] (
    [CloudNotificationTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CloudNotificationTypeName] VARCHAR (50)     NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CloudNotificationTypeMaster] PRIMARY KEY CLUSTERED ([CloudNotificationTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

