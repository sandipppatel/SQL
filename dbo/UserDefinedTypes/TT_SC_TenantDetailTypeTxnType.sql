CREATE TYPE [dbo].[TT_SC_TenantDetailTypeTxnType] AS TABLE (
    [TenantMasterId]     INT            NOT NULL,
    [TenantDetailTypeId] INT            NOT NULL,
    [Value]              NVARCHAR (MAX) NOT NULL,
    [ChildValue]         NVARCHAR (MAX) NULL);


GO

