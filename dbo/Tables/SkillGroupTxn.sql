CREATE TABLE [dbo].[SkillGroupTxn] (
    [SkillGroupTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillGroupID]    INT              NOT NULL,
    [SkillID]         INT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_SkillGroupTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillGroupTxn] PRIMARY KEY CLUSTERED ([SkillGroupTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

