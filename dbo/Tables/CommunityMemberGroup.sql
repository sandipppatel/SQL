CREATE TABLE [dbo].[CommunityMemberGroup] (
    [CommunityMemberGroupID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityGroupID]       INT              NOT NULL,
    [CommunityMemberID]      INT              NOT NULL,
    [JoinedDate]             DATETIME         NULL,
    [RemovedDate]            DATETIME         NULL,
    [AddedBy]                INT              NOT NULL,
    [IsAdmin]                BIT              CONSTRAINT [DF_CommunityMemberGroup_IsAdmin] DEFAULT ((0)) NOT NULL,
    [IsActive]               BIT              CONSTRAINT [DF_CommunityMemberGroup_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberGroup] PRIMARY KEY CLUSTERED ([CommunityMemberGroupID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberGroup_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityMemberGroup_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberGroup_CommunityMemberMaster1] FOREIGN KEY ([AddedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

