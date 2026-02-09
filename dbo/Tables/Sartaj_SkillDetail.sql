CREATE TABLE [dbo].[Sartaj_SkillDetail] (
    [SkillDetailID] INT              NOT NULL,
    [SkillsID]      INT              NOT NULL,
    [SkillID]       INT              NOT NULL,
    [SkillLevelID]  INT              NOT NULL,
    [LastUsed]      INT              NULL,
    [YearsUsed]     NUMERIC (5, 2)   NULL,
    [CompanyID]     TINYINT          NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

