CREATE TABLE [dbo].[CloudNotification] (
    [CloudNotificationID]         INT              IDENTITY (1, 2) NOT FOR REPLICATION NOT NULL,
    [IsSend]                      BIT              CONSTRAINT [DF_CloudNotification_IsSend] DEFAULT ((0)) NULL,
    [UserID]                      INT              NULL,
    [CandidateID]                 INT              NULL,
    [CandidateName]               VARCHAR (100)    NULL,
    [RequirementID]               INT              NULL,
    [RequirementCode]             VARCHAR (50)     NULL,
    [NotificationRequestDateTime] DATETIME         NOT NULL,
    [NotificationID]              INT              NOT NULL,
    [SendDatetime]                DATETIME         NULL,
    [IsRead]                      BIT              DEFAULT ((0)) NOT NULL,
    [NotificationOpenUrl]         VARCHAR (500)    NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_CloudNotification_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [CloudNotificationTypeID]     INT              NULL,
    CONSTRAINT [PK_CloudNotification] PRIMARY KEY CLUSTERED ([CloudNotificationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CloudNotification_NotificationNameMaster] FOREIGN KEY ([NotificationID]) REFERENCES [dbo].[NotificationNameMaster] ([NotificationID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID]
    ON [dbo].[CloudNotification]([UserID] ASC)
    INCLUDE([CloudNotificationID], [CandidateID], [CandidateName], [RequirementID], [RequirementCode], [NotificationRequestDateTime], [NotificationID], [IsRead], [NotificationOpenUrl]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_UserID_CompanyID_NotificationRequestDateTime]
    ON [dbo].[CloudNotification]([UserID] ASC, [CompanyID] ASC, [NotificationRequestDateTime] ASC)
    INCLUDE([CloudNotificationID], [CandidateID], [CandidateName], [RequirementID], [RequirementCode], [NotificationID], [IsRead], [NotificationOpenUrl]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_CloudNotification]
    ON [dbo].[CloudNotification]([UserID] ASC, [IsRead] ASC, [NotificationRequestDateTime] ASC, [NotificationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_CloudNotification_UserID_CandidateID_RequirementID]
    ON [dbo].[CloudNotification]([UserID] ASC, [CandidateID] ASC, [RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_IsSend_UserID_NotificationRequestDateTime]
    ON [dbo].[CloudNotification]([IsSend] ASC, [UserID] ASC, [NotificationRequestDateTime] ASC)
    INCLUDE([CloudNotificationID], [CandidateID], [CandidateName], [RequirementID], [RequirementCode], [NotificationID], [NotificationOpenUrl]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'ActionTakenDateTime, InterviewDateTime, SubmissionDatetime', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CloudNotification', @level2type = N'COLUMN', @level2name = N'NotificationRequestDateTime';


GO

