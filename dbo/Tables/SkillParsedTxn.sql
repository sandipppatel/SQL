CREATE TABLE [dbo].[SkillParsedTxn] (
    [SkillParsedTxnID]    INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]       INT              NULL,
    [SkillSourceID]       INT              NOT NULL,
    [CreatedDate]         DATETIME         NULL,
    [NumberOfUpdates]     INT              NOT NULL,
    [RequirementSkillsID] INT              NULL,
    [IsActive]            BIT              NULL,
    [Priority]            INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_SkillParsedTxn_RequirementSkillsID] FOREIGN KEY ([RequirementSkillsID]) REFERENCES [dbo].[RequirementSkills] ([RequirementSkillsID]),
    CONSTRAINT [FK_SkillParsedTxn_SkillSource] FOREIGN KEY ([SkillSourceID]) REFERENCES [dbo].[SkillSource] ([SkillSourceID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[SkillParsedTxn]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO

