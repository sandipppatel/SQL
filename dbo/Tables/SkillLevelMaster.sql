CREATE TABLE [dbo].[SkillLevelMaster] (
    [SkillLevelID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillLevelName] VARCHAR (100)    NOT NULL,
    [OrderID]        TINYINT          NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_SkillLevelMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillLevelMaster] PRIMARY KEY CLUSTERED ([SkillLevelID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

