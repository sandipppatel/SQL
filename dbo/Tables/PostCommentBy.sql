CREATE TABLE [dbo].[PostCommentBy] (
    [PostCommentByID]       INT              IDENTITY (1, 1) NOT NULL,
    [ParentPostCommentByID] INT              NULL,
    [PostID]                INT              NULL,
    [CommunityMemberID]     INT              NULL,
    [Comment]               VARCHAR (1024)   NOT NULL,
    [IsActive]              BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]          DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([PostCommentByID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    FOREIGN KEY ([ParentPostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID]),
    FOREIGN KEY ([ParentPostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID]),
    FOREIGN KEY ([ParentPostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID]),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    CONSTRAINT [FK__PostComme__Commu__7094A836] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK__PostComme__PostI__6FA083FD] FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID])
);


GO

