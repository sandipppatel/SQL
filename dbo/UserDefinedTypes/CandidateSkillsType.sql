CREATE TYPE [dbo].[CandidateSkillsType] AS TABLE (
    [SkillDetailID] INT            NULL,
    [SkillID]       INT            NULL,
    [SkillLevelID]  INT            NULL,
    [LastUsed]      INT            NULL,
    [YearsUsed]     NUMERIC (5, 2) NULL);


GO

