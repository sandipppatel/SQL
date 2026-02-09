CREATE TABLE [dbo].[TagMemberInPostOrCommentTxn] (
    [TagID]             INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID] INT              NOT NULL,
    [PostID]            INT              NULL,
    [PostCommentByID]   INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TagMemberInPostOrCommentTxn] PRIMARY KEY CLUSTERED ([TagID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [TagMemberInPostOrCommentTxn_CommunityMemberMaster_FK] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [TagMemberInPostOrCommentTxn_Post_FK] FOREIGN KEY ([PostID]) REFERENCES [dbo].[Post] ([PostID]),
    CONSTRAINT [TagMemberInPostOrCommentTxn_PostCommentBy_FK] FOREIGN KEY ([PostCommentByID]) REFERENCES [dbo].[PostCommentBy] ([PostCommentByID])
);


GO

