CREATE TABLE [dbo].[TenantTemplateCategoryMaster] (
    [TenantTemplateCategoryMasterId] INT           NOT NULL,
    [CategoryName]                   VARCHAR (250) NOT NULL,
    [ModuleName]                     VARCHAR (250) NULL,
    [IsActive]                       BIT           NOT NULL,
    CONSTRAINT [PK_TenantTemplateCategoryMaster] PRIMARY KEY CLUSTERED ([TenantTemplateCategoryMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

