CREATE TABLE [dbo].[AutomationCampaignMaster] (
    [CampaignID]   INT           IDENTITY (1, 1) NOT NULL,
    [CampaignName] VARCHAR (250) NULL,
    [Description]  VARCHAR (500) NULL,
    [TriggerEvent] VARCHAR (250) NULL,
    [IsActive]     BIT           NULL,
    [CreatedDate]  DATETIME      DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([CampaignID] ASC) WITH (FILLFACTOR = 90)
);


GO

