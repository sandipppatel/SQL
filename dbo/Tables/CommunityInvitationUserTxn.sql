CREATE TABLE [dbo].[CommunityInvitationUserTxn] (
    [CommunityInvitationUserTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityInvitationId]        INT              NULL,
    [UserId]                       INT              NOT NULL,
    [NewCommunityInvitationId]     INT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitationUserTxn] PRIMARY KEY CLUSTERED ([CommunityInvitationUserTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityInvitationUserTxn_CommunityInvitation] FOREIGN KEY ([CommunityInvitationId]) REFERENCES [dbo].[CommunityInvitation] ([CommunityInvitationId])
);


GO

