CREATE TABLE [dbo].[InvoicePDFGenerate] (
    [InvoicePDFID]  INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]      INT              NOT NULL,
    [InvoiceNo]     VARCHAR (50)     NULL,
    [InvoiceDate]   DATETIME         NULL,
    [InvoiceAmount] DECIMAL (18, 2)  NULL,
    [CreatedBy]     INT              NULL,
    [CreatedDate]   DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    [CompanyID]     TINYINT          NULL,
    CONSTRAINT [PK_InvoicePDFGenerate] PRIMARY KEY CLUSTERED ([InvoicePDFID] ASC) WITH (FILLFACTOR = 90)
);


GO

