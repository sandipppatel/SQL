CREATE TABLE [dbo].[PostCommentLikedBy] (
    [PostCommentLikedByID] INT              IDENTITY (1, 1) NOT NULL,
    [PostCommentByID]      INT              NULL,
    [CommunityMemberID]    INT              NULL,
    [IsActive]             BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]          DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]         DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PostCommentLikedBy] PRIMARY KEY CLUSTERED ([PostCommentLikedByID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_PostCommentLikedBy_CommunityMemberMAster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_PostCommentLikedBy_PostCommentBy] FOREIGN KEY ([PostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID])
);


GO

