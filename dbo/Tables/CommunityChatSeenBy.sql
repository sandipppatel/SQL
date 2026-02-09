CREATE TABLE [dbo].[CommunityChatSeenBy] (
    [CommunityChatSeenByID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityChatID]       INT              NOT NULL,
    [SeenByID]              INT              NOT NULL,
    [SeenAt]                DATETIME         NULL,
    [ChatStatus]            TINYINT          DEFAULT ((0)) NOT NULL,
    [CommunityGroupID]      INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityChatSeenBy] PRIMARY KEY CLUSTERED ([CommunityChatSeenByID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityChatSeenBy_CommunityChat] FOREIGN KEY ([CommunityChatID]) REFERENCES [dbo].[CommunityChat] ([CommunityChatID]),
    CONSTRAINT [FK_CommunityChatSeenBy_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityChatSeenBy_CommunityMemberMaster] FOREIGN KEY ([SeenByID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

