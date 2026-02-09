CREATE TABLE [dbo].[CommunityEnableModuleTxn] (
    [CommunityEnableModuleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityModuleMasterID]    INT              NOT NULL,
    [CommunityGroupID]           INT              NOT NULL,
    [CreatedDate]                DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEnableModuleTxn] PRIMARY KEY CLUSTERED ([CommunityEnableModuleTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CommunityEnableModuleTxn_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID]),
    CONSTRAINT [FK_CommunityEnableModuleTxn_CommunityModuleMaster] FOREIGN KEY ([CommunityModuleMasterID]) REFERENCES [dbo].[CommunityModuleMaster] ([CommunityModuleMasterID])
);


GO

