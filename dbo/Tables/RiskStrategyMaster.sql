CREATE TABLE [dbo].[RiskStrategyMaster] (
    [RiskStrategyID]   TINYINT      IDENTITY (1, 1) NOT NULL,
    [RiskStrategyName] VARCHAR (50) NOT NULL,
    [IsActive]         BIT          NOT NULL,
    CONSTRAINT [PK_RiskStrategyMaster] PRIMARY KEY CLUSTERED ([RiskStrategyID] ASC) WITH (FILLFACTOR = 90)
);


GO

