CREATE TABLE [dbo].[SkillMaster] (
    [SkillID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillName]   VARCHAR (1000)   NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_SkillMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    [IsActive]    BIT              NULL,
    [CreatedDate] DATETIME         CONSTRAINT [DF_SkillMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK_SkillMaster] PRIMARY KEY CLUSTERED ([SkillID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_SkillMaster_SkillID]
    ON [dbo].[SkillMaster]([SkillID] ASC)
    INCLUDE([SkillName]) WITH (FILLFACTOR = 90);


GO

CREATE FULLTEXT INDEX ON [dbo].[SkillMaster]
    ([SkillName] LANGUAGE 1033)
    KEY INDEX [PK_SkillMaster]
    ON [SkillMasterCatalog];


GO

