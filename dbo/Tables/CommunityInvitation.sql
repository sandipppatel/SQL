CREATE TABLE [dbo].[CommunityInvitation] (
    [CommunityInvitationId]     INT              IDENTITY (1, 1) NOT NULL,
    [CommunityInvitationTypeId] INT              NOT NULL,
    [InviteTo]                  VARCHAR (255)    NOT NULL,
    [InviteFrom]                INT              NOT NULL,
    [InviteSentDate]            DATETIME         CONSTRAINT [DF_CommunityInvitation_InviteSentDate] DEFAULT (getdate()) NOT NULL,
    [Subject]                   VARCHAR (50)     NOT NULL,
    [EmailBody]                 VARCHAR (MAX)    NOT NULL,
    [InviteToCommunityID]       INT              NOT NULL,
    [SharedCommunityID]         INT              NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityInvitation] PRIMARY KEY CLUSTERED ([CommunityInvitationId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityInvitation_CommunityInvitationTypeMaster] FOREIGN KEY ([CommunityInvitationTypeId]) REFERENCES [dbo].[CommunityInvitationTypeMaster] ([CommunityInvitationTypeId])
);


GO

