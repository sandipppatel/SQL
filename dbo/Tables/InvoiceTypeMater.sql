CREATE TABLE [dbo].[InvoiceTypeMater] (
    [InvoiceTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [InvoiceTypeText] VARCHAR (20)     NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceTypeMater] PRIMARY KEY CLUSTERED ([InvoiceTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

