CREATE TYPE [dbo].[VeteranUserAdditionalSkillForeignLangType] AS TABLE (
    [VeteranUserAdditionalSkillForeignLangID] INT           NULL,
    [LanguageName]                            VARCHAR (50)  NULL,
    [Dialect]                                 VARCHAR (100) NULL,
    [ProficiencyInSpeakingID]                 TINYINT       NULL,
    [ProficiencyInWrittingID]                 TINYINT       NULL,
    [ProficiencyInReadingID]                  TINYINT       NULL,
    [ProficiencyInTranslationID]              TINYINT       NULL);


GO

