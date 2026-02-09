CREATE TABLE [dbo].[CommunityClientMemberTxn] (
    [CommunityClientMemberTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]          INT              NOT NULL,
    [CommunityClientID]          INT              NOT NULL,
    [IsActive]                   BIT              CONSTRAINT [DF_CommunityClientMemberTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [IsBelongToOtherCommunity]   BIT              DEFAULT ((0)) NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityClientMemberTxn] PRIMARY KEY CLUSTERED ([CommunityClientMemberTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityClientMemberTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityClientMemberTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

