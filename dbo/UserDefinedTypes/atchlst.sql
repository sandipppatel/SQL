CREATE TYPE [dbo].[atchlst] AS TABLE (
    [AttachmentName]      VARCHAR (300)   NULL,
    [AttachedDocument]    VARBINARY (MAX) NULL,
    [DocumentExtension]   VARCHAR (10)    NULL,
    [DocumentType]        VARCHAR (255)   NULL,
    [CreatedModifiedDate] DATETIME        NULL);


GO

