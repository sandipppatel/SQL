CREATE TABLE [dbo].[CommunityMemberRSVP] (
    [CommunityMemberRSVPID]       INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberInvitationID] INT              NOT NULL,
    [RSVPOn]                      DATETIME         CONSTRAINT [DF_CommunityMemberRSVP_RSVPOn] DEFAULT (getdate()) NOT NULL,
    [IsAccept]                    BIT              CONSTRAINT [DF_CommunityMemberRSVP_IsAccept] DEFAULT ((0)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberRSVP] PRIMARY KEY CLUSTERED ([CommunityMemberRSVPID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberRSVP_CommunityMemberInvitation] FOREIGN KEY ([CommunityMemberInvitationID]) REFERENCES [dbo].[CommunityMemberInvitation] ([CommunityMemberInvitationID])
);


GO

