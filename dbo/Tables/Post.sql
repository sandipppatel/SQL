CREATE TABLE [dbo].[Post] (
    [PostID]            INT              IDENTITY (1, 1) NOT NULL,
    [PostType]          INT              NULL,
    [PostedMemberID]    INT              NULL,
    [Text]              VARCHAR (1024)   NOT NULL,
    [IsPublic]          BIT              DEFAULT ((1)) NOT NULL,
    [IsActive]          BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]       DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]      DATETIME         NULL,
    [CommunityClientID] INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CommunityGroupID]  INT              NULL,
    PRIMARY KEY CLUSTERED ([PostID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    FOREIGN KEY ([PostedMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    FOREIGN KEY ([PostType]) REFERENCES [dbo].[PostTypeMaster] ([PostTypeMasterID]),
    FOREIGN KEY ([PostType]) REFERENCES [dbo].[PostTypeMaster] ([PostTypeMasterID]),
    FOREIGN KEY ([PostType]) REFERENCES [dbo].[PostTypeMaster] ([PostTypeMasterID]),
    CONSTRAINT [FK__Post__CommunityC__3B37A8B6] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK__Post__PostedMemb__5D81D3C2] FOREIGN KEY ([PostedMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK__Post__PostType__5C8DAF89] FOREIGN KEY ([PostType]) REFERENCES [dbo].[PostTypeMaster] ([PostTypeMasterID])
);


GO

