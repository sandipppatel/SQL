CREATE TABLE [dbo].[CommunityEventAssignedSlot] (
    [CommunityEventAssignedSlotID]    INT              IDENTITY (1, 1) NOT NULL,
    [CommunityEventParticipantSlotID] INT              NOT NULL,
    [InterviewID]                     INT              NOT NULL,
    [InterviewDetailID]               INT              NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventAssignedSlot] PRIMARY KEY CLUSTERED ([CommunityEventAssignedSlotID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEventAssignedSlot_CommunityEventParticipantSlot] FOREIGN KEY ([CommunityEventParticipantSlotID]) REFERENCES [dbo].[CommunityEventParticipantSlot] ([CommunityEventParticipantSlotID]),
    CONSTRAINT [FK_CommunityEventAssignedSlot_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID])
);


GO

