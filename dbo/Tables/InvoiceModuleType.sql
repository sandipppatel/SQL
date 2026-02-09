CREATE TABLE [dbo].[InvoiceModuleType] (
    [InvoiceModuleTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [InvoiceModuleText]   VARCHAR (50)     NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceModuleType] PRIMARY KEY CLUSTERED ([InvoiceModuleTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

