CREATE TABLE [dbo].[InterviewReminder] (
    [InterviewReminderID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewID]         INT              NOT NULL,
    [ReminderSendDate]    DATETIME         NULL,
    [ReminderSendBy]      INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InterviewReminder_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewReminder] PRIMARY KEY CLUSTERED ([InterviewReminderID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewReminder_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewReminder_UserMaster] FOREIGN KEY ([ReminderSendBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

