CREATE TYPE [dbo].[CustomerPaymentDetailType] AS TABLE (
    [SrNo]                          INT             NOT NULL,
    [InvoiceMasterID]               INT             NOT NULL,
    [InvoiceDate]                   DATETIME        NOT NULL,
    [InvoiceNo]                     VARCHAR (50)    NOT NULL,
    [InvOriginalAmount]             DECIMAL (18, 2) NULL,
    [InvAmountDue]                  DECIMAL (18, 2) NULL,
    [InvCreditUsedAmount]           DECIMAL (18, 2) NULL,
    [InvPaymentAmount]              DECIMAL (18, 2) NULL,
    [CreditCustomerPaymentMasterID] VARCHAR (50)    NULL,
    [UsedCreditAmt]                 VARCHAR (250)   NULL);


GO

