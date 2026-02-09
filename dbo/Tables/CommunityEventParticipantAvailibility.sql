CREATE TABLE [dbo].[CommunityEventParticipantAvailibility] (
    [CommunityEventParticipantAvailibilityID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]                       INT              NOT NULL,
    [CommunityEventID]                        INT              NOT NULL,
    [FromTime]                                NVARCHAR (10)    NOT NULL,
    [ToTime]                                  NVARCHAR (10)    NOT NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventParticipantAvailibility] PRIMARY KEY CLUSTERED ([CommunityEventParticipantAvailibilityID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEventParticipantAvailibility_CommunityEventMaster] FOREIGN KEY ([CommunityEventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID])
);


GO

