CREATE TYPE [dbo].[TT_SC_EmailToCandidateAttachmentType] AS TABLE (
    [EmailToCandidateID] INT             NULL,
    [AttachmentName]     VARCHAR (300)   NULL,
    [AttachedDocument]   VARBINARY (MAX) NULL,
    [DocumentExtension]  VARCHAR (10)    NULL,
    [DocumentType]       VARCHAR (255)   NULL);


GO

