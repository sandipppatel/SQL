CREATE TABLE [dbo].[SkillSetTxn] (
    [SkillSetTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillSetID]    INT              NULL,
    [RelatedSkill]  VARCHAR (1000)   NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_SkillSetTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillSetTxn] PRIMARY KEY CLUSTERED ([SkillSetTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SkillSetTxn_SkillSet] FOREIGN KEY ([SkillSetID]) REFERENCES [dbo].[SkillSet] ([SkillSetID])
);


GO

