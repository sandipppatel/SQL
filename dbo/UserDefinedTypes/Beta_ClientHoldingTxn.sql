CREATE TYPE [dbo].[Beta_ClientHoldingTxn] AS TABLE (
    [ClientHoldingTxnID] INT NULL,
    [ClientID]           INT NOT NULL,
    [UserID]             INT NOT NULL,
    [RoleID]             INT NOT NULL,
    [IsPrimary]          BIT NULL);


GO

