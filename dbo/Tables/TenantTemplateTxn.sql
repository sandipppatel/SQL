CREATE TABLE [dbo].[TenantTemplateTxn] (
    [TenantTemplateTxnId]            INT              IDENTITY (1, 1) NOT NULL,
    [TenantTemplateTypeId]           INT              NOT NULL,
    [TenantMasterId]                 INT              NOT NULL,
    [Title]                          NVARCHAR (512)   NOT NULL,
    [Subject]                        NVARCHAR (512)   NOT NULL,
    [Body]                           NVARCHAR (MAX)   NOT NULL,
    [HashTags]                       NVARCHAR (MAX)   NULL,
    [IsActive]                       BIT              CONSTRAINT [DF_TenantTemplateTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [TenantTemplateLayoutTxnId]      INT              CONSTRAINT [DF_TenantTemplateTxn_TenantTemplateLayoutTxnId] DEFAULT ((0)) NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    [ForInternalUser]                BIT              DEFAULT ((0)) NOT NULL,
    [TenantTemplateCategoryMasterId] INT              NULL,
    [CreatedBy]                      INT              NULL,
    [CreatedDate]                    DATETIME         NULL,
    [UpdatedBy]                      INT              NULL,
    [UpdatedDate]                    DATETIME         NULL,
    CONSTRAINT [PK_TenantTemplateTxn] PRIMARY KEY CLUSTERED ([TenantTemplateTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantTemplateTxn_TenantMaster] FOREIGN KEY ([TenantMasterId]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID]),
    CONSTRAINT [FK_TenantTemplateTxn_TenantTemplateType] FOREIGN KEY ([TenantTemplateTypeId]) REFERENCES [dbo].[TenantTemplateType] ([TenantTemplateTypeId])
);


GO

