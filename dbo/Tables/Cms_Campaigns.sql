CREATE TABLE [dbo].[Cms_Campaigns] (
    [CampaignId]   INT            IDENTITY (1, 1) NOT NULL,
    [CampaignName] NVARCHAR (200) NULL,
    [CampaignType] NVARCHAR (20)  NULL,
    [SendMethod]   NVARCHAR (20)  NULL,
    [ScheduledAt]  DATETIME       NULL,
    [CreatedBy]    NVARCHAR (100) NULL,
    [CreatedAt]    DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([CampaignId] ASC)
);


GO

