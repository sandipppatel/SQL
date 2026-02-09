CREATE TABLE [dbo].[Cms_CampaignEmailTracking] (
    [Id]             INT            IDENTITY (1, 1) NOT NULL,
    [CampaignId]     INT            NULL,
    [AudienceId]     INT            NULL,
    [EventType]      NVARCHAR (50)  NULL,
    [EventTimestamp] DATETIME       NULL,
    [MessageId]      NVARCHAR (255) NULL,
    [Details]        NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([Id] ASC),
    FOREIGN KEY ([AudienceId]) REFERENCES [dbo].[Cms_CampaignAudience] ([AudienceId]),
    FOREIGN KEY ([CampaignId]) REFERENCES [dbo].[Cms_Campaigns] ([CampaignId])
);


GO

