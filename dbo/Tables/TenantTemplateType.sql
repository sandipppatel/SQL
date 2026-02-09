CREATE TABLE [dbo].[TenantTemplateType] (
    [TenantTemplateTypeId] INT              NOT NULL,
    [TypeName]             NVARCHAR (512)   NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantTemplateType] PRIMARY KEY CLUSTERED ([TenantTemplateTypeId] ASC) WITH (FILLFACTOR = 90)
);


GO

