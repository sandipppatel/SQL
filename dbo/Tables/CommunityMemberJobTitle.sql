CREATE TABLE [dbo].[CommunityMemberJobTitle] (
    [CommunityMemberJobTitleID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]         INT              NOT NULL,
    [CommunityJobTitleID]       INT              NULL,
    [CommunityJobTitleName]     VARCHAR (150)    NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberJobTitle] PRIMARY KEY CLUSTERED ([CommunityMemberJobTitleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberJobTitle_CommunityJobTitleMaster] FOREIGN KEY ([CommunityJobTitleID]) REFERENCES [dbo].[CommunityJobTitleMaster] ([CommunityJobTitleID]),
    CONSTRAINT [FK_CommunityMemberJobTitle_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

