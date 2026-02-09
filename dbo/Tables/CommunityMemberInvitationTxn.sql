CREATE TABLE [dbo].[CommunityMemberInvitationTxn] (
    [CommunityMemberInvitationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]              INT              NOT NULL,
    [CommunityMemberInvitationID]    INT              NOT NULL,
    [NewCommunityInvitationId]       INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [pk_CommunityMemberInvitationTxn] PRIMARY KEY CLUSTERED ([CommunityMemberInvitationTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberInvitationTxn_CommunityMemberInvitation] FOREIGN KEY ([CommunityMemberInvitationID]) REFERENCES [dbo].[CommunityMemberInvitation] ([CommunityMemberInvitationID]),
    CONSTRAINT [FK_CommunityMemberInvitationTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID])
);


GO

