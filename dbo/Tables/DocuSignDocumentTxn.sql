CREATE TABLE [dbo].[DocuSignDocumentTxn] (
    [DocuSignDocumentTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DocuSignId]            INT              NOT NULL,
    [DocumentId]            VARCHAR (50)     NOT NULL,
    [DocumentName]          VARCHAR (150)    NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignDocumentTxn] PRIMARY KEY CLUSTERED ([DocuSignDocumentTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_DocuSignDocumentTxn_DocuSignId_DocumentId_DocumentName]
    ON [dbo].[DocuSignDocumentTxn]([DocuSignId] ASC, [DocumentId] ASC, [DocumentName] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_DocuSignDocumentTxn_DocuSignId]
    ON [dbo].[DocuSignDocumentTxn]([DocuSignId] ASC)
    INCLUDE([DocuSignDocumentTxnId], [DocumentId], [DocumentName]) WITH (FILLFACTOR = 90);


GO

