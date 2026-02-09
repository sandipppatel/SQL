CREATE TABLE [dbo].[AutomationMultipleSelectionCampaign] (
    [MultipleSelectionCampaignID] INT      IDENTITY (1, 1) NOT NULL,
    [SelectionCampaignID]         INT      NULL,
    [StepID]                      INT      NULL,
    [CreatedDate]                 DATETIME DEFAULT (getdate()) NULL,
    [UserID]                      INT      NULL,
    PRIMARY KEY CLUSTERED ([MultipleSelectionCampaignID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([SelectionCampaignID]) REFERENCES [dbo].[AutomationCampaignSelection] ([SelectionCampaignID]),
    FOREIGN KEY ([StepID]) REFERENCES [dbo].[AutomationCampaignSteps] ([CampaignStepID])
);


GO

