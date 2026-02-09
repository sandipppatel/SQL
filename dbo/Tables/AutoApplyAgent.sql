CREATE TABLE [dbo].[AutoApplyAgent] (
    [AutoApplyAgentID] INT      IDENTITY (1, 1) NOT NULL,
    [RequirementID]    INT      NULL,
    [CreatedDate]      DATETIME NULL,
    [SourceID]         INT      NULL,
    PRIMARY KEY CLUSTERED ([AutoApplyAgentID] ASC) WITH (FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = ON)
);


GO

