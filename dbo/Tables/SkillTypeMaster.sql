CREATE TABLE [dbo].[SkillTypeMaster] (
    [SkillTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SkillTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_SkillTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SkillTypeMaster] PRIMARY KEY CLUSTERED ([SkillTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

