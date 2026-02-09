CREATE TABLE [dbo].[CommunityInvitationResponse] (
    [CommunityInvitationResponseId]  INT              IDENTITY (1, 1) NOT NULL,
    [CommunityInvitationId]          INT              NULL,
    [ResponseDate]                   DATETIME         NULL,
    [CommunityRegistrationRequestID] INT              NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitationResponse] PRIMARY KEY CLUSTERED ([CommunityInvitationResponseId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityInvitationResponse_CommunityRegistrationRequest] FOREIGN KEY ([CommunityRegistrationRequestID]) REFERENCES [dbo].[CommunityRegistrationRequest] ([CommunityRegistrationRequestID])
);


GO

