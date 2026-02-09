CREATE TABLE [dbo].[CommunityInvitationStatusTxn] (
    [CommunityInvitationStatusTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityInvitationId]          INT              NULL,
    [CommunityRegistrationRequestID] INT              NULL,
    [StatusId]                       INT              NOT NULL,
    [CreatedDateTime]                DATETIME         CONSTRAINT [DF_CommunityInvitationStatusTxn_CreatedDateTime] DEFAULT (getdate()) NOT NULL,
    [IsAcceptedBySATeam]             BIT              CONSTRAINT [DF_CommunityInvitationStatusTxn_IsAcceptedBySATeam] DEFAULT ((0)) NOT NULL,
    [IsAcceptedByClient]             BIT              CONSTRAINT [DF_CommunityInvitationStatusTxn_IsAcceptedByClient] DEFAULT ((0)) NOT NULL,
    [ReasonToReject]                 VARCHAR (500)    NULL,
    [SubDomainUrl]                   VARCHAR (500)    NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitationStatusTxn] PRIMARY KEY CLUSTERED ([CommunityInvitationStatusTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityInvitationStatusTxn_CommunityEventStatusMaster] FOREIGN KEY ([StatusId]) REFERENCES [dbo].[CommunityEventStatusMaster] ([EventStatusID]),
    CONSTRAINT [FK_CommunityInvitationStatusTxn_CommunityInvitation] FOREIGN KEY ([CommunityInvitationId]) REFERENCES [dbo].[CommunityInvitation] ([CommunityInvitationId]),
    CONSTRAINT [FK_CommunityInvitationStatusTxn_CommunityRegistrationRequest] FOREIGN KEY ([CommunityRegistrationRequestID]) REFERENCES [dbo].[CommunityRegistrationRequest] ([CommunityRegistrationRequestID])
);


GO

