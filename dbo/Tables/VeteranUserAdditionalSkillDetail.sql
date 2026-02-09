CREATE TABLE [dbo].[VeteranUserAdditionalSkillDetail] (
    [VeteranUserAdditionalSkillDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserAdditionalSkillID]       INT              NOT NULL,
    [Hobby]                              VARCHAR (150)    NULL,
    [ProficiencyID]                      INT              NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAdditionalSkillDetail] PRIMARY KEY CLUSTERED ([VeteranUserAdditionalSkillDetailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserAdditionalSkillDetail_ProficiencyNaster] FOREIGN KEY ([ProficiencyID]) REFERENCES [dbo].[ProficiencyMaster] ([ProficiencyID]),
    CONSTRAINT [FK_VeteranUserAdditionalSkillDetail_VeteranUserAdditionalSkill] FOREIGN KEY ([VeteranUserAdditionalSkillID]) REFERENCES [dbo].[VeteranUserAdditionalSkill] ([VeteranUserAdditionalSkillID])
);


GO

