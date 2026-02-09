CREATE TABLE [dbo].[CommunityEventTiming] (
    [CommunityEventTimingID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityEventID]       INT              NOT NULL,
    [StartTime]              DATETIME         NOT NULL,
    [EndTime]                DATETIME         NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventTimin] PRIMARY KEY CLUSTERED ([CommunityEventTimingID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEventTimin_CommunityEventMaster] FOREIGN KEY ([CommunityEventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID])
);


GO

