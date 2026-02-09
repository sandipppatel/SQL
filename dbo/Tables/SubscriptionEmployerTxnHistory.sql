CREATE TABLE [dbo].[SubscriptionEmployerTxnHistory] (
    [SubscriptionEmployerTxnHistoryID]         INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionEmployerTxnID]                INT              NOT NULL,
    [InvoiceNumber]                            VARCHAR (20)     NULL,
    [MaxUniqueJob]                             INT              NOT NULL,
    [UsedUniquejob]                            INT              NOT NULL,
    [CarryForwardUniqueJob]                    INT              CONSTRAINT [DF_SubscriptionEmployerTxnHistory_CarryForwardUniqueJob] DEFAULT ((0)) NOT NULL,
    [PreviousSubscriptionEmployerTxnHistoryID] INT              NULL,
    [PaymentModeID]                            INT              NOT NULL,
    [PlanStatusID]                             INT              NOT NULL,
    [SubscriptionStatusID]                     INT              NOT NULL,
    [UserID]                                   INT              NOT NULL,
    [StartDate]                                DATETIME         NOT NULL,
    [EndDate]                                  DATETIME         NOT NULL,
    [CreatedBy]                                INT              NOT NULL,
    [CreatedDate]                              DATETIME         NOT NULL,
    [ModifiedBy]                               INT              NULL,
    [ModifiedDate]                             DATETIME         NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionEmployerTxnHistory] PRIMARY KEY CLUSTERED ([SubscriptionEmployerTxnHistoryID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionEmployerTxnHistory_PlanStatusMaster] FOREIGN KEY ([PlanStatusID]) REFERENCES [dbo].[PlanStatusMaster] ([PlanStatusID]),
    CONSTRAINT [FK_SubscriptionEmployerTxnHistory_SubscriptionEmployerTxn] FOREIGN KEY ([SubscriptionEmployerTxnID]) REFERENCES [dbo].[SubscriptionEmployerTxn] ([SubscriptionEmployerTxnID]),
    CONSTRAINT [FK_SubscriptionEmployerTxnHistory_SubscriptionStatus] FOREIGN KEY ([SubscriptionStatusID]) REFERENCES [dbo].[SubscriptionStatus] ([SubscriptionStatusID])
);


GO

