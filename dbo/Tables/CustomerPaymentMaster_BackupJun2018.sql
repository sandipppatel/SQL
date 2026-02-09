CREATE TABLE [dbo].[CustomerPaymentMaster_BackupJun2018] (
    [CustomerPaymentMasterID]        INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                       INT              NOT NULL,
    [PaymentAmount]                  NUMERIC (18, 2)  NULL,
    [PaymentDate]                    DATETIME         NULL,
    [Reference]                      VARCHAR (150)    NULL,
    [CustomerBalance]                NUMERIC (18, 2)  NULL,
    [Memo]                           VARCHAR (500)    NULL,
    [AmountDue]                      NUMERIC (18, 2)  NULL,
    [AppliedAmount]                  NUMERIC (18, 2)  NULL,
    [DiscountAndCreditAppliedAmount] NUMERIC (18, 2)  NULL,
    [TransactionTypeID]              TINYINT          NOT NULL,
    [CreatedBy]                      INT              NOT NULL,
    [CreatedDate]                    DATETIME         NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL
);


GO

