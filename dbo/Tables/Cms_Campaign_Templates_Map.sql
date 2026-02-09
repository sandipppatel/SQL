CREATE TABLE [dbo].[Cms_Campaign_Templates_Map] (
    [Id]              INT IDENTITY (1, 1) NOT NULL,
    [CampaignId]      INT NULL,
    [EmailTemplateId] INT NULL,
    [SMSTemplateId]   INT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC),
    FOREIGN KEY ([CampaignId]) REFERENCES [dbo].[Cms_Campaigns] ([CampaignId]),
    FOREIGN KEY ([EmailTemplateId]) REFERENCES [dbo].[Cms_CampaignEmailTemplates] ([TemplateId]),
    FOREIGN KEY ([SMSTemplateId]) REFERENCES [dbo].[Cms_CampaignSMSTemplates] ([TemplateId])
);


GO

