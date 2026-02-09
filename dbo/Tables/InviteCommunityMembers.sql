CREATE TABLE [dbo].[InviteCommunityMembers] (
    [InviteCommunityMemberId] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]               NVARCHAR (50)    NOT NULL,
    [LastName]                NVARCHAR (50)    NOT NULL,
    [Email]                   NVARCHAR (1000)  NOT NULL,
    [CommunityRoleIds]        VARCHAR (50)     NULL,
    [CommunityGroupID]        INT              NULL,
    [IsDeclined]              BIT              DEFAULT ((0)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID])
);


GO

