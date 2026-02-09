CREATE TABLE [dbo].[DocuSignEnvelopeStatusMaster] (
    [DocuSignEnvelopeStatusId] INT              IDENTITY (1, 1) NOT NULL,
    [StatusText]               VARCHAR (50)     NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DocuSignEnvelopeStatusMaster] PRIMARY KEY CLUSTERED ([DocuSignEnvelopeStatusId] ASC) WITH (FILLFACTOR = 90)
);


GO

