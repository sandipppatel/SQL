CREATE TABLE [dbo].[SkillSource_backup] (
    [SkillSourceID]  INT              IDENTITY (1, 1) NOT NULL,
    [Skills]         VARCHAR (MAX)    NULL,
    [Source]         VARCHAR (150)    NULL,
    [SkillCount]     INT              NULL,
    [ProcessedSkill] VARCHAR (25)     NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

