CREATE TABLE [dbo].[RequirementSkill] (
    [RequirementSkillID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [MandatorySkill1]    VARCHAR (500)    NULL,
    [MandatorySkill2]    VARCHAR (500)    NULL,
    [MandatorySkill3]    VARCHAR (500)    NULL,
    [MandatorySkill4]    VARCHAR (500)    NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_RequirementSkill_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [Skills]             VARCHAR (1000)   NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSkill] PRIMARY KEY CLUSTERED ([RequirementSkillID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSkill_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementSkill_RequirementID]
    ON [dbo].[RequirementSkill]([RequirementID] ASC)
    INCLUDE([MandatorySkill1], [MandatorySkill2], [MandatorySkill3], [MandatorySkill4]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

