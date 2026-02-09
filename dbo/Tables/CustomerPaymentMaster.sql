CREATE TABLE [dbo].[CustomerPaymentMaster] (
    [CustomerPaymentMasterID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]                INT              NOT NULL,
    [PaymentAmount]           NUMERIC (18, 2)  NULL,
    [PaymentDate]             DATETIME         NULL,
    [Reference]               VARCHAR (150)    NULL,
    [CustomerBalance]         NUMERIC (18, 2)  NULL,
    [Memo]                    VARCHAR (500)    NULL,
    [AmountDue]               NUMERIC (18, 2)  NULL,
    [AppliedAmount]           NUMERIC (18, 2)  NULL,
    [CreditAppliedAmount]     NUMERIC (18, 2)  NULL,
    [TransactionTypeID]       TINYINT          NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_CustomerPaymentMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_CustomerPaymentMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [AvailableCredit]         NUMERIC (18, 2)  NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CustomerPaymentMaster] PRIMARY KEY CLUSTERED ([CustomerPaymentMasterID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CustomerPaymentMaster_FinanceClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[FinanceClientMaster] ([FinanceClientID]),
    CONSTRAINT [FK_CustomerPaymentMaster_TransactionTypeMaster] FOREIGN KEY ([TransactionTypeID]) REFERENCES [dbo].[TransactionTypeMaster] ([TransactionTypeID])
);


GO

