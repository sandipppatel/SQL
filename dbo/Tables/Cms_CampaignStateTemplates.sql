CREATE TABLE [dbo].[Cms_CampaignStateTemplates] (
    [StateTemplateId]   INT            IDENTITY (1, 1) NOT NULL,
    [StateName]         NVARCHAR (100) NULL,
    [StateAbbreviation] NVARCHAR (2)   NULL,
    [CreatedBy]         NVARCHAR (100) NULL,
    [CreatedAt]         DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([StateTemplateId] ASC)
);


GO

