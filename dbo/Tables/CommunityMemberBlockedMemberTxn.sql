CREATE TABLE [dbo].[CommunityMemberBlockedMemberTxn] (
    [CommunityMemberBlockedMemberTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]                 INT              NOT NULL,
    [BlockCommunityMemberID]            INT              NOT NULL,
    [CreatedDate]                       DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberBlockedMemberTxn] PRIMARY KEY CLUSTERED ([CommunityMemberBlockedMemberTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityMemberBlockedMemberTxn_Block_CommunityMemberMaster] FOREIGN KEY ([BlockCommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberBlockedMemberTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

