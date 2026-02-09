CREATE TABLE [dbo].[DocuSignEnvelopeStatusTxn] (
    [DocuSignEnvelopeStatusTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DocuSignId]                  INT              NOT NULL,
    [DocuSignEnvelopeStatusId]    INT              NOT NULL,
    [LastUpdatedDate]             DATETIME         NOT NULL,
    [FromPortal]                  TINYINT          NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignEnvelopeStatusTxn] PRIMARY KEY CLUSTERED ([DocuSignEnvelopeStatusTxnId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1 = From App and 2 = From Career Portal', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'DocuSignEnvelopeStatusTxn', @level2type = N'COLUMN', @level2name = N'FromPortal';


GO

