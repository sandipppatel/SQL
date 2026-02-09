CREATE TYPE [dbo].[SkillDetailWaySkillUsedType] AS TABLE (
    [SkillDetailSkillUsedID] INT            NULL,
    [SkillDetailID]          INT            NULL,
    [SkillID]                INT            NULL,
    [SkillLevelID]           INT            NULL,
    [LastUsed]               INT            NULL,
    [YearsUsed]              NUMERIC (5, 2) NULL,
    [WaySkillUsed]           VARCHAR (200)  NULL);


GO

