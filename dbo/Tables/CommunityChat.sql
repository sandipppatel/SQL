CREATE TABLE [dbo].[CommunityChat] (
    [CommunityChatID]       INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberIDTo]   INT              NULL,
    [CommunityMemberIDFrom] INT              NOT NULL,
    [ChatMessage]           VARCHAR (MAX)    NULL,
    [TimeStamp]             DATETIME         NOT NULL,
    [Status]                TINYINT          CONSTRAINT [DF_CommunityChat_Status] DEFAULT ((0)) NOT NULL,
    [ChatType]              INT              NULL,
    [CommunityGroupID]      INT              NULL,
    [ChatOriginMasterID]    INT              CONSTRAINT [DF_CommunityChat_ChatOriginID] DEFAULT ((0)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [ReplyChatID]           INT              NULL,
    CONSTRAINT [PK_CommunityChat] PRIMARY KEY CLUSTERED ([CommunityChatID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityChat_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityChat_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberIDFrom]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityChat_CommunityMemberMaster1] FOREIGN KEY ([CommunityMemberIDTo]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

