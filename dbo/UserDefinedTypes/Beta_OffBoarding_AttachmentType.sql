CREATE TYPE [dbo].[Beta_OffBoarding_AttachmentType] AS TABLE (
    [ContractorTerminationRequestID] INT             NULL,
    [AttachmentName]                 VARCHAR (300)   NULL,
    [AttachedDocument]               VARBINARY (MAX) NULL,
    [DocumentExtension]              VARCHAR (10)    NULL,
    [DocumentType]                   VARCHAR (255)   NULL,
    [IsKT]                           BIT             NULL);


GO

