CREATE TABLE [dbo].[CommunityMemberConfiguration] (
    [CommunityMemberConfigurationID]     INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]                  INT              NOT NULL,
    [HideDeclinedEvents]                 BIT              CONSTRAINT [DF_CommunityMemberConfiguration_HideDeclinedEvents] DEFAULT ((0)) NULL,
    [NotifyOnEventInvitation]            BIT              CONSTRAINT [DF_CommunityMemberConfiguration_NotifyOnEventInvitation] DEFAULT ((1)) NULL,
    [OpenForMentorship]                  BIT              CONSTRAINT [DF_CommunityMemberConfiguration_openForMentorship] DEFAULT ((0)) NULL,
    [LookingForMentors]                  BIT              CONSTRAINT [DF_CommunityMemberConfiguration_lookingForMentors] DEFAULT ((0)) NULL,
    [ProfessionalGoals]                  VARCHAR (1000)   NULL,
    [Hobbies]                            VARCHAR (1000)   NULL,
    [HideFirstDayChecklist]              BIT              CONSTRAINT [HideFirstDayChecklist_Default] DEFAULT ((0)) NOT NULL,
    [NotifyOnCommunityAnnouncements]     BIT              DEFAULT ((0)) NULL,
    [NotifyOnCommunityMessages]          BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnCommunityCalendarReminders] BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnNewRequestRoles]            BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnNewRequestHiring]           BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnNewRequestEvent]            BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnNewRequestCommunity]        BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnHiringProcessSubmission]    BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnHiringProcessInterview]     BIT              DEFAULT ((0)) NOT NULL,
    [NotifyOnHiringProcessHired]         BIT              DEFAULT ((0)) NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberConfiguration] PRIMARY KEY CLUSTERED ([CommunityMemberConfigurationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberConfiguration_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

