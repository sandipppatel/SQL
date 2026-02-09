CREATE TABLE [dbo].[SubscriptionEmployerTxnReferenceManual] (
    [SubscriptionEmployerTxnReferenceManualID] INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionEmployerTxnHistoryID]         INT              NOT NULL,
    [PaypalSubscriberDetailID]                 INT              NOT NULL,
    [ActualPrice]                              DECIMAL (9, 2)   NOT NULL,
    [PaidPrice]                                DECIMAL (9, 2)   NOT NULL,
    [DiscountPercentage]                       DECIMAL (9, 2)   NOT NULL,
    [PaymentNote]                              VARCHAR (1000)   NULL,
    [PaymentAttachmentFilePath]                VARCHAR (255)    NULL,
    [PaymentDate]                              DATETIME         NOT NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionEmployerTxnReferenceManual] PRIMARY KEY CLUSTERED ([SubscriptionEmployerTxnReferenceManualID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionEmployerTxnReferenceManual_PaypalSubscriberDetail] FOREIGN KEY ([PaypalSubscriberDetailID]) REFERENCES [dbo].[PaypalSubscriberDetail] ([PaypalSubscriberDetailID]),
    CONSTRAINT [FK_SubscriptionEmployerTxnReferenceManual_SubscriptionEmployerTxnHistory] FOREIGN KEY ([SubscriptionEmployerTxnHistoryID]) REFERENCES [dbo].[SubscriptionEmployerTxnHistory] ([SubscriptionEmployerTxnHistoryID])
);


GO

