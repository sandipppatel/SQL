CREATE TABLE [dbo].[SkillSet] (
    [SkillSetID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillSetName] VARCHAR (1000)   NOT NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_SkillSet_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__SkillSet__16901E0463D6223E] PRIMARY KEY CLUSTERED ([SkillSetID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE FULLTEXT INDEX ON [dbo].[SkillSet]
    ([SkillSetName] LANGUAGE 1033)
    KEY INDEX [PK__SkillSet__16901E0463D6223E]
    ON [RequirementSkillSet];


GO

