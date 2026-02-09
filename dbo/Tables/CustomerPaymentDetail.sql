CREATE TABLE [dbo].[CustomerPaymentDetail] (
    [CustomerPaymentDetailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CustomerPaymentMasterID] INT              NOT NULL,
    [InvoiceMasterID]         INT              NOT NULL,
    [InvoiceDate]             DATETIME         NULL,
    [InvoiceNo]               VARCHAR (50)     NULL,
    [InvOriginalAmount]       NUMERIC (18, 2)  NULL,
    [InvAmountDue]            NUMERIC (18, 2)  NULL,
    [InvPaymentAmount]        NUMERIC (18, 2)  NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_CustomerPaymentDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InvCreditUsedAmount]     NUMERIC (18, 2)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerPaymentDetail] PRIMARY KEY CLUSTERED ([CustomerPaymentDetailID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CustomerPaymentDetail_CustomerPaymentMaster] FOREIGN KEY ([CustomerPaymentMasterID]) REFERENCES [dbo].[CustomerPaymentMaster] ([CustomerPaymentMasterID]),
    CONSTRAINT [FK_CustomerPaymentDetail_InvoiceMaster] FOREIGN KEY ([InvoiceMasterID]) REFERENCES [dbo].[InvoiceMaster] ([InvoiceMasterID])
);


GO

