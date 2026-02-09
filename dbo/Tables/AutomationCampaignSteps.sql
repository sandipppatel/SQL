CREATE TABLE [dbo].[AutomationCampaignSteps] (
    [CampaignStepID]      INT           IDENTITY (1, 1) NOT NULL,
    [CampaignID]          INT           NULL,
    [StepNumber]          INT           NULL,
    [Description]         VARCHAR (500) NULL,
    [ActionType]          VARCHAR (50)  NULL,
    [ConditionLogic]      VARCHAR (250) NULL,
    [TenantTemplateTxnId] INT           NULL,
    [NoOfDaysInterval]    INT           NULL,
    [NextStepID_Success]  INT           NULL,
    [NextStepID_Fail]     INT           NULL,
    [CreatedDate]         DATETIME      DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([CampaignStepID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[AutomationCampaignMaster] ([CampaignID]),
    FOREIGN KEY ([TenantTemplateTxnId]) REFERENCES [dbo].[TenantTemplateTxn] ([TenantTemplateTxnId])
);


GO

