CREATE TABLE [dbo].[AdminInvitation] (
    [AdminInvitationID]     INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]             VARCHAR (50)     NOT NULL,
    [LastName]              VARCHAR (50)     NULL,
    [Email]                 VARCHAR (150)    NOT NULL,
    [SenderMemberID]        INT              NOT NULL,
    [CommunityClientID]     INT              NOT NULL,
    [InvitationDate]        DATETIME         CONSTRAINT [DF_AdminInvitation_InvitationDate] DEFAULT (getdate()) NOT NULL,
    [CommunityLocationID]   INT              NULL,
    [CommunityDepartMentID] INT              NULL,
    [CommunityRoleID]       INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AdminInvitation] PRIMARY KEY CLUSTERED ([AdminInvitationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AdminInvitation_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_AdminInvitation_CommunityMemberMaster] FOREIGN KEY ([SenderMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_AdminInvitation_CommunityRoleMaster] FOREIGN KEY ([CommunityRoleID]) REFERENCES [dbo].[CommunityRoleMaster] ([CommunityRoleID])
);


GO

