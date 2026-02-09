CREATE TABLE [dbo].[HashTagMaster] (
    [HashTagMasterId]      INT             IDENTITY (1, 1) NOT NULL,
    [TenantTemplateTypeId] INT             NOT NULL,
    [Name]                 NVARCHAR (250)  NOT NULL,
    [Description]          NVARCHAR (2000) NOT NULL,
    [IsActive]             BIT             NOT NULL,
    [CreatedBy]            INT             NOT NULL,
    [CreatedDate]          DATETIME        NOT NULL,
    [UpdatedBy]            INT             NULL,
    [UpdatedDate]          DATETIME        NULL,
    CONSTRAINT [PK_HashTagMaster] PRIMARY KEY CLUSTERED ([HashTagMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

