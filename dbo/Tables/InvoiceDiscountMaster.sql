CREATE TABLE [dbo].[InvoiceDiscountMaster] (
    [InvoiceDiscountID] TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [DiscountTypeText]  VARCHAR (50)     NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_InvoiceDiscountMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InvoiceDiscountMaster] PRIMARY KEY CLUSTERED ([InvoiceDiscountID] ASC) WITH (FILLFACTOR = 80)
);


GO

