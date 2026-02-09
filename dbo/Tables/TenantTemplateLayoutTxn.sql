CREATE TABLE [dbo].[TenantTemplateLayoutTxn] (
    [TenantTemplateLayoutTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]            INT              NOT NULL,
    [Title]                     NVARCHAR (1024)  NOT NULL,
    [Layout]                    NVARCHAR (MAX)   NOT NULL,
    [IsActive]                  BIT              NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantTemplateLayoutTxn] PRIMARY KEY CLUSTERED ([TenantTemplateLayoutTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantTemplateLayoutTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

