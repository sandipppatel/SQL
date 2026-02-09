CREATE TABLE [dbo].[VeteranUserAdditionalSkill] (
    [VeteranUserAdditionalSkillID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [UserID]                       INT              NOT NULL,
    [IsMemberOfOrg]                BIT              NULL,
    [IsSpeakAnyForeignLanguages]   BIT              NULL,
    [CreatedBy]                    INT              NULL,
    [CreatedDate]                  DATETIME         CONSTRAINT [DF_VeteranUserAdditionalSkill_CreatedDate] DEFAULT (getdate()) NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAdditionalSkill] PRIMARY KEY CLUSTERED ([VeteranUserAdditionalSkillID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

