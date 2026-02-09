CREATE TABLE [dbo].[CommunityGroupMemberRoleTxn] (
    [CommunityGroupMemberRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]             INT              NOT NULL,
    [CommunityRoleID]               INT              NOT NULL,
    [CommunityGroupID]              INT              NOT NULL,
    [Description]                   VARCHAR (1000)   NULL,
    [IsApproved]                    BIT              NULL,
    [CreatedBy]                     INT              NULL,
    [MemberActionID]                INT              NULL,
    [ActionTakenDate]               DATETIME         NULL,
    [CreatedDate]                   DATETIME         NULL,
    [ActionTakenBy]                 INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityGroupMemberRoleTxn] PRIMARY KEY CLUSTERED ([CommunityGroupMemberRoleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityGroupMemberRoleTxn_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityGroupMemberRoleTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityGroupMemberRoleTxn_CommunityMemberMAster_ActionTakenBy] FOREIGN KEY ([ActionTakenBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityGroupMemberRoleTxn_CommunityMemberMaster_createdby] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityGroupMemberRoleTxn_CommunityRoleMaster] FOREIGN KEY ([CommunityRoleID]) REFERENCES [dbo].[CommunityRoleMaster] ([CommunityRoleID])
);


GO

