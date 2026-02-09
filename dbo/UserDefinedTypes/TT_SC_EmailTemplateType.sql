CREATE TYPE [dbo].[TT_SC_EmailTemplateType] AS TABLE (
    [EmailTo]             NVARCHAR (MAX) NULL,
    [EmailSubject]        NVARCHAR (MAX) NULL,
    [EmailBody]           NVARCHAR (MAX) NULL,
    [CCTo]                NVARCHAR (MAX) NULL,
    [BCCTo]               NVARCHAR (MAX) NULL,
    [TenantTemplateTxnID] INT            NULL);


GO

