CREATE TABLE [dbo].[CommunityInvitationMemberMapping] (
    [CandidateCommunityMappingTxnId] INT              NOT NULL,
    [CandidateCommunityMappingID]    INT              NULL,
    [UserCompanyTxnID]               INT              NULL,
    [ClientUserTxnID]                INT              NULL,
    [CommunityInvitationId]          INT              NULL,
    [UserCommunityMappingID]         INT              NULL,
    [NewCommunityInvitationId]       INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitationMemberMapping] PRIMARY KEY CLUSTERED ([CandidateCommunityMappingTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityInvitationMemberMapping_CommunityInvitation] FOREIGN KEY ([CommunityInvitationId]) REFERENCES [dbo].[CommunityInvitation] ([CommunityInvitationId])
);


GO

