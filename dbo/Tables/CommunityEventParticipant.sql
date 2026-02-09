CREATE TABLE [dbo].[CommunityEventParticipant] (
    [CommunityEventParticipantID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]           INT              NOT NULL,
    [CommunityEventID]            INT              NOT NULL,
    [EventStatusID]               INT              CONSTRAINT [DF_CommunityEventParticipant_EventStatusID] DEFAULT ((1)) NOT NULL,
    [ResponseText]                VARCHAR (4000)   NULL,
    [ResponseDate]                DATETIME         CONSTRAINT [DF_CommunityEventParticipant_ResponceDate] DEFAULT (getdate()) NOT NULL,
    [Rating]                      INT              NULL,
    [Comments]                    VARCHAR (2000)   NULL,
    [FeedbackDate]                DATETIME         NULL,
    [InterviewDuration]           NVARCHAR (10)    NULL,
    [Breaktime]                   NVARCHAR (10)    NULL,
    [IsPrivate]                   BIT              DEFAULT ((1)) NOT NULL,
    [IsHelpFul]                   BIT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventParticipant] PRIMARY KEY CLUSTERED ([CommunityEventParticipantID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityEventMaster_CommunityEventMaster] FOREIGN KEY ([CommunityEventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID]),
    CONSTRAINT [FK_CommunityEventMaster_CommunityEventStatusMaster] FOREIGN KEY ([EventStatusID]) REFERENCES [dbo].[CommunityEventStatusMaster] ([EventStatusID]),
    CONSTRAINT [FK_CommunityEventMaster_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

