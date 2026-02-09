CREATE TABLE [dbo].[CommunityEventParticipantSlot] (
    [CommunityEventParticipantSlotID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityEventSlotID]            INT              NOT NULL,
    [CommunityEventID]                INT              NOT NULL,
    [UserID]                          INT              NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventParticipantSlot] PRIMARY KEY CLUSTERED ([CommunityEventParticipantSlotID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEventParticipantSlot_CommunityEventMaster] FOREIGN KEY ([CommunityEventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID]),
    CONSTRAINT [FK_CommunityEventParticipantSlot_CommunityEventSlot] FOREIGN KEY ([CommunityEventSlotID]) REFERENCES [dbo].[CommunityEventSlot] ([CommunityEventSlotID])
);


GO

