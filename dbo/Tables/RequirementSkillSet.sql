CREATE TABLE [dbo].[RequirementSkillSet] (
    [RequirementSkillSetID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]         INT              NULL,
    [SkillSetID]            INT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_RequirementSkillSet_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSkillSet] PRIMARY KEY CLUSTERED ([RequirementSkillSetID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSkillSet_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementSkillSet_SkillSet] FOREIGN KEY ([SkillSetID]) REFERENCES [dbo].[SkillSet] ([SkillSetID])
);


GO

