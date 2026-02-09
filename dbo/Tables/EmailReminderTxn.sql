CREATE TABLE [dbo].[EmailReminderTxn] (
    [NotificationID]            INT      IDENTITY (1, 1) NOT NULL,
    [SelectionID]               INT      NULL,
    [EmailSendDate]             DATETIME NULL,
    [EmailNotificationToUserId] INT      NULL,
    PRIMARY KEY CLUSTERED ([NotificationID] ASC) WITH (FILLFACTOR = 90)
);


GO

