CREATE TABLE [dbo].[CommunityMembeRoleOpenTo] (
    [CommunityMembeRoleOpenToID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberRoleTxnID]   INT              NOT NULL,
    [IsOpen]                     BIT              CONSTRAINT [DF_CommunityMembeRoleOpenTo_IsOpen] DEFAULT ((0)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityMembeRoleOpenTo] PRIMARY KEY CLUSTERED ([CommunityMembeRoleOpenToID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMembeRoleOpenTo_CommunityMemberRoleTxn] FOREIGN KEY ([CommunityMemberRoleTxnID]) REFERENCES [dbo].[CommunityMemberRoleTxn] ([CommunityMemberRoleTxnID])
);


GO

