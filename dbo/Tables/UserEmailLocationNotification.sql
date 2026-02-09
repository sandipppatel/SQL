CREATE TABLE [dbo].[UserEmailLocationNotification] (
    [UserEmailLocationNotificationID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                          INT              NOT NULL,
    [JobEmailNotificationTypeID]      INT              NOT NULL,
    [CountryID]                       INT              NOT NULL,
    [StateID]                         INT              NULL,
    [IsActive]                        BIT              NOT NULL,
    [CreatedDate]                     DATETIME         NOT NULL,
    [CreatedBy]                       INT              NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserEmailLocationNotification] PRIMARY KEY CLUSTERED ([UserEmailLocationNotificationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserEmailLocationNotification_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    CONSTRAINT [FK_UserEmailLocationNotification_StateMaster] FOREIGN KEY ([StateID]) REFERENCES [dbo].[StateMaster] ([StateID]),
    CONSTRAINT [FK_UserEmailLocationNotification_UserEmailLocationNotification] FOREIGN KEY ([JobEmailNotificationTypeID]) REFERENCES [dbo].[JobEmailNotificationType] ([JobEmailNotificationTypeID]),
    CONSTRAINT [FK_UserEmailLocationNotification_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

