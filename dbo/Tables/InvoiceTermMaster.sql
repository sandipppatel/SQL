CREATE TABLE [dbo].[InvoiceTermMaster] (
    [InvoiceTermID] TINYINT          NOT NULL,
    [TermTypeText]  VARCHAR (50)     NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_InvoiceTermMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

