CREATE TABLE [dbo].[SkillCatMaster] (
    [RequirementID] INT              NOT NULL,
    [SkillID]       INT              NOT NULL,
    [Category1]     INT              CONSTRAINT [DF_SkillCatMaster_Category1] DEFAULT ((0)) NOT NULL,
    [Category2]     INT              CONSTRAINT [DF_SkillCatMaster_Category2] DEFAULT ((0)) NOT NULL,
    [Category3]     INT              CONSTRAINT [DF_SkillCatMaster_Category3] DEFAULT ((0)) NOT NULL,
    [Category4]     INT              CONSTRAINT [DF_SkillCatMaster_Category4] DEFAULT ((0)) NOT NULL,
    [Category5]     INT              CONSTRAINT [DF_SkillCatMaster_Category5] DEFAULT ((0)) NOT NULL,
    [Category6]     INT              CONSTRAINT [DF_SkillCatMaster_Category6] DEFAULT ((0)) NOT NULL,
    [Category7]     INT              CONSTRAINT [DF_SkillCatMaster_Category7] DEFAULT ((0)) NOT NULL,
    [Category8]     INT              CONSTRAINT [DF_SkillCatMaster_Category8] DEFAULT ((0)) NOT NULL,
    [Category9]     INT              CONSTRAINT [DF_SkillCatMaster_Category9] DEFAULT ((0)) NOT NULL,
    [Category10]    INT              CONSTRAINT [DF_SkillCatMaster_Category10] DEFAULT ((0)) NOT NULL,
    [Category11]    INT              CONSTRAINT [DF_SkillCatMaster_Category11] DEFAULT ((0)) NOT NULL,
    [Category12]    INT              CONSTRAINT [DF_SkillCatMaster_Category12] DEFAULT ((0)) NOT NULL,
    [Category13]    INT              CONSTRAINT [DF_SkillCatMaster_Category13] DEFAULT ((0)) NOT NULL,
    [Category14]    INT              CONSTRAINT [DF_SkillCatMaster_Category14] DEFAULT ((0)) NOT NULL,
    [Category15]    INT              CONSTRAINT [DF_SkillCatMaster_Category15] DEFAULT ((0)) NOT NULL,
    [Category16]    INT              CONSTRAINT [DF_SkillCatMaster_Category16] DEFAULT ((0)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

