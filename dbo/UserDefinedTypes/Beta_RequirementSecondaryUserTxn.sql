CREATE TYPE [dbo].[Beta_RequirementSecondaryUserTxn] AS TABLE (
    [ReqSecondaryUserTxnID] INT NOT NULL,
    [RequirementID]         INT NOT NULL,
    [TeamLeadID]            INT NULL,
    [AccountManagerID]      INT NULL,
    [SDMID]                 INT NULL);


GO

