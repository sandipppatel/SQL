CREATE TABLE [dbo].[MemberInvitation] (
    [ClientInvitationID]         INT              IDENTITY (1, 1) NOT NULL,
    [InvitedByCommunityMemberID] INT              NULL,
    [InvitedByCandidateID]       INT              NULL,
    [CommunityMemberTypeId]      INT              NOT NULL,
    [UserID]                     INT              NULL,
    [ClientID]                   INT              NULL,
    [CompanyID]                  INT              NULL,
    [ReceiverName]               VARCHAR (250)    NULL,
    [OrganizationName]           VARCHAR (250)    NULL,
    [EmailID]                    VARCHAR (200)    NOT NULL,
    [ContactNo]                  VARCHAR (20)     NULL,
    [InviteDate]                 DATETIME         CONSTRAINT [DF_ClientInvitation_InviteDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientInvitation] PRIMARY KEY CLUSTERED ([ClientInvitationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

