CREATE TABLE [dbo].[CommunityMemberProfilePic] (
    [CommunityMemberProfilePicID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberProfileID]    INT              NOT NULL,
    [CommunityFileObjectID]       INT              NOT NULL,
    [CreatedDate]                 DATETIME         CONSTRAINT [DF_CommunityMemberProfilePic_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    [PictureType]                 INT              NULL,
    CONSTRAINT [PK_CommunityMemberProfilePic] PRIMARY KEY CLUSTERED ([CommunityMemberProfilePicID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberProfilePic_CommunityFileObjectMaster1] FOREIGN KEY ([CommunityFileObjectID]) REFERENCES [dbo].[CommunityFileObjectMaster] ([CommunityFileObjectID]),
    CONSTRAINT [FK_CommunityMemberProfilePic_CommunityMemberProfile] FOREIGN KEY ([CommunityMemberProfileID]) REFERENCES [dbo].[CommunityMemberProfile] ([CommunityMemberProfileID])
);


GO

