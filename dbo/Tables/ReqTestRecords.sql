CREATE TABLE [dbo].[ReqTestRecords] (
    [RequirementId]             INT              NOT NULL,
    [JobTitleText]              VARCHAR (200)    NOT NULL,
    [RequirementJobDescription] NVARCHAR (MAX)   NULL,
    [CityName]                  VARCHAR (100)    NULL,
    [StateShortName]            VARCHAR (3)      NULL,
    [ZIPCode]                   NVARCHAR (15)    NULL,
    [CountryName]               VARCHAR (3)      NULL,
    [SkillName]                 NVARCHAR (MAX)   NULL,
    [KeyWordText]               VARCHAR (8000)   NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL
);


GO

