CREATE TABLE [dbo].[PostParticipant] (
    [PostParticipantID] INT              IDENTITY (1, 1) NOT NULL,
    [PostID]            INT              NULL,
    [CommunityMemberID] INT              NULL,
    [IsActive]          BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]       DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PostParticipantID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    CONSTRAINT [FK__PostParti__Commu__69E7AAA7] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

