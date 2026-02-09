CREATE TABLE [dbo].[RTNCloudNotification] (
    [RTNCloudNotificationID]      INT              IDENTITY (2, 2) NOT NULL,
    [IsSend]                      BIT              CONSTRAINT [DF_RTNCloudNotification_IsSend] DEFAULT ((0)) NULL,
    [CandidateID]                 INT              NULL,
    [CandidateName]               VARCHAR (100)    NULL,
    [RequirementID]               INT              NULL,
    [RequirementCode]             VARCHAR (50)     NULL,
    [ActionID]                    INT              NULL,
    [NotificationRequestDateTime] DATETIME         NULL,
    [NotificationID]              INT              NULL,
    [SendDatetime]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_RTNCloudNotification_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [JobAlertMasterID]            INT              NULL,
    [EventsCalendarID]            INT              NULL,
    [JobAlertID]                  INT              NULL,
    [Count]                       INT              NULL,
    [IsRead]                      INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [CommunityMemberID]           INT              NULL,
    [ParticipantID]               INT              NULL,
    [CommunityEventID]            INT              NULL,
    [EventStatusID]               INT              NULL,
    [CommunityClientID]           INT              NULL,
    [CommunityRoleID]             INT              NULL,
    [CommunityMemberJobTitleID]   INT              NULL,
    [EventParticipantStatus]      INT              NULL,
    [CommunityRequestID]          INT              NULL,
    [IsAttempt]                   TINYINT          CONSTRAINT [DF_RTNCloudNotification_IsAttempt] DEFAULT ((0)) NULL,
    [UserID]                      INT              NULL,
    [PostID]                      INT              NULL,
    [CommunityGroupID]            INT              NULL,
    [ReportMemberTxnID]           INT              NULL,
    [CommunityReportPostID]       INT              NULL,
    [ReportMemberId]              INT              NULL,
    [CommentText]                 VARCHAR (500)    NULL,
    CONSTRAINT [PK_RTNCloudNotification] PRIMARY KEY CLUSTERED ([RTNCloudNotificationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RTNCloudNotification_NotificationNameMaster] FOREIGN KEY ([NotificationID]) REFERENCES [dbo].[NotificationNameMaster] ([NotificationID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_IsSend_SendDatetime_NotificationRequestDateTime_NotificationID]
    ON [dbo].[RTNCloudNotification]([IsSend] ASC, [SendDatetime] ASC, [NotificationRequestDateTime] ASC, [NotificationID] ASC) WITH (FILLFACTOR = 85);


GO

