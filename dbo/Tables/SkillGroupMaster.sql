CREATE TABLE [dbo].[SkillGroupMaster] (
    [SkillGroupID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillGroupName] VARCHAR (100)    NOT NULL,
    [CompanyID]      TINYINT          CONSTRAINT [DF_SkillGroupMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillGroupMaster] PRIMARY KEY CLUSTERED ([SkillGroupID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

