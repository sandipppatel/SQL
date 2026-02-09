CREATE TABLE [dbo].[UserCommunityMappingTxn] (
    [UserCommunityMappingID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]      INT              NOT NULL,
    [UserID]                 INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserCommunityMappingTxn] PRIMARY KEY CLUSTERED ([UserCommunityMappingID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserCommunityMappingTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

