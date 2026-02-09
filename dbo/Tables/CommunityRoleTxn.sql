CREATE TABLE [dbo].[CommunityRoleTxn] (
    [CommunityRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityClientID]  INT              NOT NULL,
    [CommunityRoleID]    INT              NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityRoleTxn] PRIMARY KEY CLUSTERED ([CommunityRoleTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityRoleTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityRoleTxn_CommunityRoleMaster] FOREIGN KEY ([CommunityRoleID]) REFERENCES [dbo].[CommunityRoleMaster] ([CommunityRoleID])
);


GO

