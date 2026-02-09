CREATE TABLE [dbo].[Cms_CampaignEmailTemplates] (
    [TemplateId]      INT            IDENTITY (1, 1) NOT NULL,
    [StateTemplateId] INT            NULL,
    [TemplateName]    NVARCHAR (100) NULL,
    [Subject]         NVARCHAR (255) NULL,
    [Body]            NVARCHAR (MAX) NULL,
    [CreatedBy]       NVARCHAR (100) NULL,
    [CreatedAt]       DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([TemplateId] ASC),
    FOREIGN KEY ([StateTemplateId]) REFERENCES [dbo].[Cms_CampaignStateTemplates] ([StateTemplateId])
);


GO

