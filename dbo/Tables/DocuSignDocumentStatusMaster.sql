CREATE TABLE [dbo].[DocuSignDocumentStatusMaster] (
    [DocuSignDocumentStatusId] INT              IDENTITY (1, 1) NOT NULL,
    [StatusText]               VARCHAR (50)     NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignDocumentStatusMaster] PRIMARY KEY CLUSTERED ([DocuSignDocumentStatusId] ASC) WITH (FILLFACTOR = 90)
);


GO

