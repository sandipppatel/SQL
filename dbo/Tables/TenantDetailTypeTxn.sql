CREATE TABLE [dbo].[TenantDetailTypeTxn] (
    [TenantDetailTypeTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]        INT              NOT NULL,
    [TenantDetailTypeId]    INT              NOT NULL,
    [Value]                 NVARCHAR (MAX)   NOT NULL,
    [ChildValue]            NVARCHAR (MAX)   NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantDetailTypeTxn] PRIMARY KEY CLUSTERED ([TenantDetailTypeTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantDetailTypeTxn_TeanantDetailType] FOREIGN KEY ([TenantDetailTypeId]) REFERENCES [dbo].[TenantDetailType] ([TenantDetailTypeId]),
    CONSTRAINT [FK_TenantDetailTypeTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

