CREATE TABLE [dbo].[CustomerCreditPaymentInvoice] (
    [CustomerCreditPaymentInvoiceID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CustomerPaymentDetailID]        INT              NOT NULL,
    [CreditCustomerPaymentMasterID]  INT              NOT NULL,
    [UsedCreditAmt]                  NUMERIC (18, 2)  NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_CustomerCreditPaymentInvoice_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerCreditPaymentInvoice] PRIMARY KEY CLUSTERED ([CustomerCreditPaymentInvoiceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CustomerCreditPaymentInvoice_CustomerPaymentDetail] FOREIGN KEY ([CustomerPaymentDetailID]) REFERENCES [dbo].[CustomerPaymentDetail] ([CustomerPaymentDetailID])
);


GO

