CREATE TYPE [dbo].[alst] AS TABLE (
    [EmailReceiveFromSvcID] INT             NULL,
    [AttachmentName]        VARCHAR (50)    NULL,
    [AttachedDocument]      VARBINARY (MAX) NULL,
    [DocumentExtension]     VARCHAR (10)    NULL,
    [DocumentType]          VARCHAR (50)    NULL,
    [CreatedModifiedDate]   DATETIME        NULL);


GO

