CREATE TABLE [dbo].[SkillAddedTxn] (
    [SkillAddedTxnID]     INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]       INT              NULL,
    [SkillSourceID]       INT              NOT NULL,
    [CreatedDate]         DATETIME         NULL,
    [NumberOfUpdates]     INT              NOT NULL,
    [RequirementSkillsID] INT              NULL,
    [UserID]              INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_SkillAddedTxn_RequirementSkillsID] FOREIGN KEY ([RequirementSkillsID]) REFERENCES [dbo].[RequirementSkills] ([RequirementSkillsID]),
    CONSTRAINT [FK_SkillAddedTxn_SkillSource] FOREIGN KEY ([SkillSourceID]) REFERENCES [dbo].[SkillSource] ([SkillSourceID]),
    CONSTRAINT [FK_SkillAddedTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_NumberOfUpdates]
    ON [dbo].[SkillAddedTxn]([RequirementID] ASC, [NumberOfUpdates] ASC) WITH (FILLFACTOR = 85);


GO

