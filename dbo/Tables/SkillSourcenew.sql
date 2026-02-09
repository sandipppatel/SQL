CREATE TABLE [dbo].[SkillSourcenew] (
    [SkillSourceID]  INT              NOT NULL,
    [Skills]         VARCHAR (MAX)    NULL,
    [Source]         VARCHAR (150)    NULL,
    [ProcessedSkill] VARCHAR (MAX)    NULL,
    [Count]          INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL
);


GO

