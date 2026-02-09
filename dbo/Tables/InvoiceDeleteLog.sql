CREATE TABLE [dbo].[InvoiceDeleteLog] (
    [InvoiceDeleteLogID] INT              IDENTITY (1, 1) NOT NULL,
    [InvoiceMasterID]    INT              NULL,
    [InvoiceDetailID]    INT              NULL,
    [UserID]             INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceDeleteLog] PRIMARY KEY CLUSTERED ([InvoiceDeleteLogID] ASC) WITH (FILLFACTOR = 90)
);


GO

