CREATE TABLE [dbo].[CommunityMemberRoleTxn] (
    [CommunityMemberRoleTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberID]        INT              NOT NULL,
    [CommunityRoleID]          INT              NOT NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [DF_CommunityMemberRoleTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [Description]              VARCHAR (1000)   NULL,
    [IsApproved]               BIT              CONSTRAINT [DF_CommunityMemberRoleTxn_IsApproved] DEFAULT (NULL) NULL,
    [CreatedBy]                INT              CONSTRAINT [DF_CommunityMemberRoleTxn_CreatedBy] DEFAULT ((0)) NOT NULL,
    [RejectReason]             VARCHAR (1000)   NULL,
    [CommunityClientID]        INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [MemberActionID]           INT              NULL,
    [ActionTakenDate]          DATETIME         CONSTRAINT [DF__Community__Actio__49544ED3] DEFAULT (getdate()) NULL,
    CONSTRAINT [PK_CommunityMemberRoleTxn] PRIMARY KEY CLUSTERED ([CommunityMemberRoleTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityMemberRoleTxn_CommunityClient] FOREIGN KEY ([CommunityClientID]) REFERENCES [dbo].[CommunityClient] ([CommunityClientID]),
    CONSTRAINT [FK_CommunityMemberRoleTxn_CommunityMemberMaster] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]),
    CONSTRAINT [FK_CommunityMemberRoleTxn_CommunityRoleMaster] FOREIGN KEY ([CommunityRoleID]) REFERENCES [dbo].[CommunityRoleMaster] ([CommunityRoleID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CommunityMemberID]
    ON [dbo].[CommunityMemberRoleTxn]([CommunityMemberID] ASC) WITH (FILLFACTOR = 90);


GO

