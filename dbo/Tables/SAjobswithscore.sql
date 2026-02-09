CREATE TABLE [dbo].[SAjobswithscore] (
    [RequirementCode]           NVARCHAR (255)   NULL,
    [JobTitleText]              NVARCHAR (255)   NULL,
    [RequirementJobDescription] NVARCHAR (MAX)   NULL,
    [ClientName]                NVARCHAR (255)   NULL,
    [MainAddress]               NVARCHAR (255)   NULL,
    [FullAddress]               NVARCHAR (255)   NULL,
    [BaseAddress]               NVARCHAR (255)   NULL,
    [CityName]                  NVARCHAR (255)   NULL,
    [StateShortName]            NVARCHAR (255)   NULL,
    [ZIPCode]                   FLOAT (53)       NULL,
    [Score]                     FLOAT (53)       NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL
);


GO

