CREATE TABLE [dbo].[InvoicePDFGenerateAttachment] (
    [InvoicePDFAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [InvoicePDFID]           INT              NULL,
    [AttachmentName]         VARCHAR (300)    NULL,
    [AttachedDocument]       VARBINARY (MAX)  NULL,
    [AttachmentExtension]    VARCHAR (10)     NULL,
    [AttachmentType]         VARCHAR (100)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoicePDFGenerateAttachment] PRIMARY KEY CLUSTERED ([InvoicePDFAttachmentID] ASC) WITH (FILLFACTOR = 90)
);


GO

