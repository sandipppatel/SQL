CREATE TABLE [dbo].[Cms_Campaign_Audience_Map] (
    [Id]         INT IDENTITY (1, 1) NOT NULL,
    [CampaignId] INT NULL,
    [AudienceId] INT NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC),
    FOREIGN KEY ([AudienceId]) REFERENCES [dbo].[Cms_CampaignAudience] ([AudienceId]),
    FOREIGN KEY ([CampaignId]) REFERENCES [dbo].[Cms_Campaigns] ([CampaignId])
);


GO

