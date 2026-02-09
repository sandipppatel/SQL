CREATE TABLE [dbo].[ML_SkillMaster] (
    [SkillID]   INT              IDENTITY (1, 1) NOT NULL,
    [SkillName] VARCHAR (1000)   NOT NULL,
    [CompanyID] INT              NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

