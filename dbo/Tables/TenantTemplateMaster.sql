CREATE TABLE [dbo].[TenantTemplateMaster] (
    [TenantTemplateMasterId] INT              NOT NULL,
    [TenantTemplateTypeId]   INT              NOT NULL,
    [Title]                  NVARCHAR (512)   NOT NULL,
    [Subject]                NVARCHAR (512)   NOT NULL,
    [Body]                   NVARCHAR (MAX)   NOT NULL,
    [HashTags]               NVARCHAR (MAX)   NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantTemplateMaster] PRIMARY KEY CLUSTERED ([TenantTemplateMasterId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_TenantTemplateMaster_TenantTemplateType] FOREIGN KEY ([TenantTemplateTypeId]) REFERENCES [dbo].[TenantTemplateType] ([TenantTemplateTypeId])
);


GO

