CREATE TABLE [dbo].[CommunityEventSlot] (
    [CommunityEventSlotID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityEventID]     INT              NOT NULL,
    [StartTime]            DATETIME         NOT NULL,
    [EndTime]              DATETIME         NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventAvailability] PRIMARY KEY CLUSTERED ([CommunityEventSlotID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

