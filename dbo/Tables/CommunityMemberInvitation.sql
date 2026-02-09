CREATE TABLE [dbo].[CommunityMemberInvitation] (
    [CommunityMemberInvitationID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]                   VARCHAR (50)     NOT NULL,
    [LastName]                    VARCHAR (50)     NULL,
    [Email]                       VARCHAR (150)    NOT NULL,
    [CommunityClientID]           INT              NOT NULL,
    [InvitationDate]              DATETIME         CONSTRAINT [DF_CommunityMemberInvitation_InvitationDate] DEFAULT (getdate()) NOT NULL,
    [CommunityLocationID]         INT              NULL,
    [CommunityDepartMentID]       INT              NULL,
    [CommunityJobTitleID]         INT              NULL,
    [CommunityRoleID]             INT              NULL,
    [CommunityJobTitleName]       VARCHAR (150)    NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMemberInvitation] PRIMARY KEY CLUSTERED ([CommunityMemberInvitationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberInvitation_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityMemberInvitation_CommunityDepartmentMaster] FOREIGN KEY ([CommunityDepartMentID]) REFERENCES [dbo].[CommunityDepartmentMaster] ([CommunityDepartmentID]),
    CONSTRAINT [FK_CommunityMemberInvitation_CommunityLocationMaster] FOREIGN KEY ([CommunityLocationID]) REFERENCES [dbo].[CommunityLocationMaster] ([CommunityLocationID]),
    CONSTRAINT [FK_CommunityMemberInvitation_CommunityRoleMaster] FOREIGN KEY ([CommunityRoleID]) REFERENCES [dbo].[CommunityRoleMaster] ([CommunityRoleID])
);


GO

