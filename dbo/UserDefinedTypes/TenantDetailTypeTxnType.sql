CREATE TYPE [dbo].[TenantDetailTypeTxnType] AS TABLE (
    [TenantMasterId]     INT            NOT NULL,
    [TenantDetailTypeId] INT            NOT NULL,
    [Value]              NVARCHAR (MAX) NOT NULL,
    [ChildValue]         NVARCHAR (MAX) NULL);


GO

