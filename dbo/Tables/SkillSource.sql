CREATE TABLE [dbo].[SkillSource] (
    [SkillSourceID]  INT              IDENTITY (1, 1) NOT NULL,
    [Skills]         VARCHAR (MAX)    NULL,
    [Source]         VARCHAR (150)    NULL,
    [Count]          INT              NULL,
    [ProcessedSkill] VARCHAR (MAX)    NULL,
    [SkillAlias]     VARCHAR (MAX)    NULL,
    [SkillCategory]  VARCHAR (50)     NULL,
    [RequirementID]  INT              NULL,
    [CreatedBy]      INT              NULL,
    [CreatedDate]    DATETIME         NULL,
    [ModifiedBy]     INT              NULL,
    [ModifiedDate]   DATETIME         NULL,
    [ISDeleted]      BIT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillSource] PRIMARY KEY CLUSTERED ([SkillSourceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE FULLTEXT INDEX ON [dbo].[SkillSource]
    ([Source] LANGUAGE 1033, [ProcessedSkill] LANGUAGE 1033)
    KEY INDEX [PK_SkillSource]
    ON [SkillSourceCatalog];


GO

