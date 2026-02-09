CREATE TYPE [dbo].[Beta_ClientHiringDocumentAttachmentType] AS TABLE (
    [HiringDocumentName]  VARCHAR (300)   NULL,
    [HiringDocument]      VARBINARY (MAX) NULL,
    [HiringDocumentLabel] VARCHAR (300)   NULL,
    [DocumentExtension]   VARCHAR (10)    NULL,
    [DocumentType]        VARCHAR (255)   NULL);


GO

