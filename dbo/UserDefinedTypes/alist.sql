CREATE TYPE [dbo].[alist] AS TABLE (
    [AttachmentName]      VARCHAR (50)    NULL,
    [AttachedDocument]    VARBINARY (MAX) NULL,
    [DocumentExtension]   VARCHAR (10)    NULL,
    [DocumentType]        VARCHAR (50)    NULL,
    [CreatedModifiedDate] DATETIME        NULL);


GO

