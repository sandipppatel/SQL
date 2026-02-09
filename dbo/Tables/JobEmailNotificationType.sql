CREATE TABLE [dbo].[JobEmailNotificationType] (
    [JobEmailNotificationTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [NotificationType]           VARCHAR (250)    NOT NULL,
    [CompanyID]                  INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobEmailNotificationType] PRIMARY KEY CLUSTERED ([JobEmailNotificationTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

