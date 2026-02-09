CREATE TYPE [dbo].[Beta_AttachmentType] AS TABLE (
    [AttachmentName]    VARCHAR (300)   NULL,
    [AttachedDocument]  VARBINARY (MAX) NULL,
    [DocumentExtension] VARCHAR (10)    NULL,
    [DocumentType]      VARCHAR (255)   NULL);


GO

