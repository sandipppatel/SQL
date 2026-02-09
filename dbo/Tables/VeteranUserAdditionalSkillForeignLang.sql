CREATE TABLE [dbo].[VeteranUserAdditionalSkillForeignLang] (
    [VeteranUserAdditionalSkillForeignLangID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserAdditionalSkillID]            INT              NOT NULL,
    [LanguageName]                            VARCHAR (50)     NULL,
    [Dialect]                                 VARCHAR (100)    NULL,
    [ProficiencyInSpeakingID]                 INT              NULL,
    [ProficiencyInWrittingID]                 INT              NULL,
    [ProficiencyInReadingID]                  INT              NULL,
    [ProficiencyInTranslationID]              INT              NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAdditionalSkillForeignLang] PRIMARY KEY CLUSTERED ([VeteranUserAdditionalSkillForeignLangID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserAdditionalSkillForeignLang_ProficiencyInReadingID] FOREIGN KEY ([ProficiencyInReadingID]) REFERENCES [dbo].[ProficiencyMaster] ([ProficiencyID]),
    CONSTRAINT [FK_VeteranUserAdditionalSkillForeignLang_ProficiencyInSpeakingID] FOREIGN KEY ([ProficiencyInSpeakingID]) REFERENCES [dbo].[ProficiencyMaster] ([ProficiencyID]),
    CONSTRAINT [FK_VeteranUserAdditionalSkillForeignLang_ProficiencyInTranslationID] FOREIGN KEY ([ProficiencyInTranslationID]) REFERENCES [dbo].[ProficiencyMaster] ([ProficiencyID]),
    CONSTRAINT [FK_VeteranUserAdditionalSkillForeignLang_ProficiencyInWrittingID] FOREIGN KEY ([ProficiencyInWrittingID]) REFERENCES [dbo].[ProficiencyMaster] ([ProficiencyID]),
    CONSTRAINT [FK_VeteranUserAdditionalSkillForeignLang_VeteranUserAdditionalSkill] FOREIGN KEY ([VeteranUserAdditionalSkillID]) REFERENCES [dbo].[VeteranUserAdditionalSkill] ([VeteranUserAdditionalSkillID])
);


GO

