CREATE TABLE [dbo].[TenantDynamicContent] (
    [TenantDynamicContentId]   INT              IDENTITY (1, 1) NOT NULL,
    [TenantMasterId]           INT              NOT NULL,
    [TenantDynamicContentType] INT              NOT NULL,
    [DynamicContent]           NVARCHAR (MAX)   NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         NOT NULL,
    [UpdatedBy]                INT              NULL,
    [UpdatedDate]              DATETIME         NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TenantDynamicContent] PRIMARY KEY CLUSTERED ([TenantDynamicContentId] ASC) WITH (FILLFACTOR = 90)
);


GO

