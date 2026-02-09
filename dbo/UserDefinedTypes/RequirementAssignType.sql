CREATE TYPE [dbo].[RequirementAssignType] AS TABLE (
    [RequirementID] INT            NULL,
    [UserID]        INT            NULL,
    [IsAssign]      BIT            NULL,
    [IsPrimary]     BIT            NULL,
    [SmartRank]     INT            NULL,
    [Score]         DECIMAL (8, 2) NULL);


GO

