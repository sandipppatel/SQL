CREATE TYPE [dbo].[Beta_PermissionAccessType] AS TABLE (
    [MenuID]               INT NULL,
    [MenuActionID]         INT NULL,
    [SuperMenuActionTxnID] INT NULL,
    [IsView]               BIT NULL,
    [IsAddEdit]            BIT NULL,
    [IsDelete]             BIT NULL);


GO

