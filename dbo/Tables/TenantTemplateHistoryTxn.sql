CREATE TABLE [dbo].[TenantTemplateHistoryTxn] (
    [TenantTemplateHistoryTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [TenantTemplateTxnId]        INT              NOT NULL,
    [TenantTemplateTypeId]       INT              NOT NULL,
    [TenantMasterId]             INT              NOT NULL,
    [Title]                      NVARCHAR (512)   NOT NULL,
    [Subject]                    NVARCHAR (512)   NOT NULL,
    [Body]                       NVARCHAR (MAX)   NOT NULL,
    [HashTags]                   NVARCHAR (MAX)   NULL,
    [IsActive]                   BIT              CONSTRAINT [DF_TenantTemplateHistoryTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [TenantTemplateLayoutTxnId]  INT              CONSTRAINT [DF_TenantTemplateHistoryTxn_TenantTemplateLayoutTxnId] DEFAULT ((0)) NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [CreatedBy]                  INT              CONSTRAINT [DF_TenantTemplateHistoryTxn_CreatedBy] DEFAULT ((1)) NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF_TenantTemplateHistoryTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]                  INT              NULL,
    [UpdatedDate]                DATETIME         NULL,
    CONSTRAINT [PK_TenantTemplateHistoryTxn] PRIMARY KEY CLUSTERED ([TenantTemplateHistoryTxnId] ASC) WITH (FILLFACTOR = 90)
);


GO

