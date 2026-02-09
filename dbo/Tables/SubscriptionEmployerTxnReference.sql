CREATE TABLE [dbo].[SubscriptionEmployerTxnReference] (
    [SubscriptionEmployerTxnReferenceID] INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionEmployerTxnHistoryID]   INT              NOT NULL,
    [PaymentReferenceID]                 VARCHAR (50)     NOT NULL,
    [SubscriptionPlanID]                 INT              NOT NULL,
    [PaypalResponse]                     VARCHAR (MAX)    NOT NULL,
    [PaypalSubscriberDetailID]           INT              NOT NULL,
    [SubscriptionPaypalResponseID]       INT              NOT NULL,
    [PaidPrice]                          DECIMAL (9, 2)   CONSTRAINT [DF_SubscriptionEmployerTxnReference_PaidPrice] DEFAULT ((0)) NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionEmployerTxnReference] PRIMARY KEY CLUSTERED ([SubscriptionEmployerTxnReferenceID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionEmployerTxnReference_PaypalSubscriberDetail] FOREIGN KEY ([PaypalSubscriberDetailID]) REFERENCES [dbo].[PaypalSubscriberDetail] ([PaypalSubscriberDetailID]),
    CONSTRAINT [FK_SubscriptionEmployerTxnReference_SubscriptionEmployerTxnHistory] FOREIGN KEY ([SubscriptionEmployerTxnHistoryID]) REFERENCES [dbo].[SubscriptionEmployerTxnHistory] ([SubscriptionEmployerTxnHistoryID]),
    CONSTRAINT [FK_SubscriptionEmployerTxnReference_SubscriptionPaypalResponse] FOREIGN KEY ([SubscriptionPaypalResponseID]) REFERENCES [dbo].[SubscriptionPaypalResponse] ([SubscriptionPaypalResponselD])
);


GO

