CREATE TABLE [dbo].[UserJobsNotificationSettings] (
    [UserJobsNotificationSettingsID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                         INT              NOT NULL,
    [AssignJobsTypeMasterID]         INT              NOT NULL,
    [JobEmailNotificationTypeID]     INT              NOT NULL,
    [CompanyID]                      INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserJobsNotificationSettings] PRIMARY KEY CLUSTERED ([UserJobsNotificationSettingsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserJobsNotificationSettings_AssignJobsTypeMaster] FOREIGN KEY ([AssignJobsTypeMasterID]) REFERENCES [dbo].[AssignJobsTypeMaster] ([AssignJobsTypeMasterID]),
    CONSTRAINT [FK_UserJobsNotificationSettings_JobEmailNotificationType] FOREIGN KEY ([JobEmailNotificationTypeID]) REFERENCES [dbo].[JobEmailNotificationType] ([JobEmailNotificationTypeID]),
    CONSTRAINT [FK_UserJobsNotificationSettings_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

