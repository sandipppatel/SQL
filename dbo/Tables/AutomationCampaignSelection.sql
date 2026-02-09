CREATE TABLE [dbo].[AutomationCampaignSelection] (
    [SelectionCampaignID] INT      IDENTITY (1, 1) NOT NULL,
    [CampaignID]          INT      NULL,
    [CandidateID]         INT      NULL,
    [RequirementID]       INT      NULL,
    [CampaignStatusID]    BIT      NULL,
    [NextActionDueDate]   DATETIME NULL,
    [CreatedDate]         DATETIME DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([SelectionCampaignID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[AutomationCampaignMaster] ([CampaignID]),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

