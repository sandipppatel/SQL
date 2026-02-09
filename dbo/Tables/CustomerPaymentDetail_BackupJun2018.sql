CREATE TABLE [dbo].[CustomerPaymentDetail_BackupJun2018] (
    [CustomerPaymentDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [CustomerPaymentMasterID] INT              NOT NULL,
    [InvoiceMasterID]         INT              NOT NULL,
    [InvoiceDate]             DATETIME         NULL,
    [InvoiceNo]               VARCHAR (50)     NULL,
    [InvOriginalAmount]       NUMERIC (18, 2)  NULL,
    [InvDiscountDate]         DATETIME         NULL,
    [InvAmountDue]            NUMERIC (18, 2)  NULL,
    [InvDiscountAmount]       NUMERIC (18, 2)  NULL,
    [InvPaymentAmount]        NUMERIC (18, 2)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL
);


GO

