CREATE TABLE [dbo].[DocuSignDocumentStatusTxn] (
    [DocuSignDocumentStatusTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DocuSignId]                  INT              NOT NULL,
    [DocuSignDocumentStatusId]    INT              NOT NULL,
    [LastpUdatedDate]             DATETIME         NOT NULL,
    [DocuSignDocumentTxnId]       INT              NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignDocumentStatusTxn] PRIMARY KEY CLUSTERED ([DocuSignDocumentStatusTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_DocuSignDocumentStatusTxn_DocuSignDocumentTxn] FOREIGN KEY ([DocuSignDocumentTxnId]) REFERENCES [dbo].[DocuSignDocumentTxn] ([DocuSignDocumentTxnId])
);


GO

CREATE NONCLUSTERED INDEX [IX_DocuSignDocumentTxnId]
    ON [dbo].[DocuSignDocumentStatusTxn]([DocuSignDocumentTxnId] ASC)
    INCLUDE([DocuSignDocumentStatusTxnId]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_DocuSignId]
    ON [dbo].[DocuSignDocumentStatusTxn]([DocuSignId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

