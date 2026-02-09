CREATE TABLE [dbo].[RiskMitigationPlanTxn] (
    [RiskMitigationPlanTxnID]    INT           IDENTITY (1, 1) NOT NULL,
    [MitigationPlan]             VARCHAR (MAX) NULL,
    [ProbabilityImpactMappingID] TINYINT       NULL,
    [CustomerComplainRegisterID] INT           NOT NULL,
    [CreatedBy]                  INT           NOT NULL,
    [CreatedDate]                DATETIME      DEFAULT (getdate()) NOT NULL,
    [RiskStrategyID]             TINYINT       NULL,
    [NextReviewDate]             DATETIME      NULL,
    [ActionDate]                 DATETIME      NULL,
    [ManagementNote]             VARCHAR (600) NULL,
    [CompanyID]                  INT           NOT NULL,
    CONSTRAINT [PK_RiskMitigationPlanTxn] PRIMARY KEY CLUSTERED ([RiskMitigationPlanTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

