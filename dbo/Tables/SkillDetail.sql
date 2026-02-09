CREATE TABLE [dbo].[SkillDetail] (
    [SkillDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillsID]      INT              NOT NULL,
    [SkillID]       INT              NOT NULL,
    [SkillLevelID]  INT              NOT NULL,
    [LastUsed]      INT              NULL,
    [YearsUsed]     NUMERIC (5, 2)   NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_SkillDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillDetail] PRIMARY KEY CLUSTERED ([SkillDetailID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SkillDetail_ResumeSkills] FOREIGN KEY ([SkillsID]) REFERENCES [dbo].[ResumeSkills] ([SkillsID]),
    CONSTRAINT [FK_SkillDetail_SkillLevelMaster] FOREIGN KEY ([SkillLevelID]) REFERENCES [dbo].[SkillLevelMaster] ([SkillLevelID]),
    CONSTRAINT [FK_SkillDetail_SkillMaster] FOREIGN KEY ([SkillID]) REFERENCES [dbo].[SkillMaster] ([SkillID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SkillDetail_SkillsID]
    ON [dbo].[SkillDetail]([SkillsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_SkillID]
    ON [dbo].[SkillDetail]([SkillID] ASC)
    INCLUDE([SkillsID]) WITH (FILLFACTOR = 90);


GO

