CREATE TABLE [dbo].[VeteranUserAdditionalSkillMemberOfOrg] (
    [VeteranUserAdditionalSkillMemberOfOrgID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VeteranUserAdditionalSkillID]            INT              NOT NULL,
    [OrgName]                                 VARCHAR (150)    NULL,
    [CapacityToVolunteer]                     VARCHAR (150)    NULL,
    [ServicePerformed]                        VARCHAR (150)    NULL,
    [AwardReceiveFromOrg]                     VARCHAR (150)    NULL,
    [LinkID]                                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VeteranUserAdditionalSkillMemberOfOrg] PRIMARY KEY CLUSTERED ([VeteranUserAdditionalSkillMemberOfOrgID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_VeteranUserAdditionalSkillMemberOfOrg_VeteranUserAdditionalSkill] FOREIGN KEY ([VeteranUserAdditionalSkillID]) REFERENCES [dbo].[VeteranUserAdditionalSkill] ([VeteranUserAdditionalSkillID])
);


GO

