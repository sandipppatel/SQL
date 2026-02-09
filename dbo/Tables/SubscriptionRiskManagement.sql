CREATE TABLE [dbo].[SubscriptionRiskManagement] (
    [SubscriptionRiskManagementID]     INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionEmployerTxnHistoryID] INT              CONSTRAINT [DF_SubscriptionRiskManagement_SubscriptionEmployerTxnHistoryID] DEFAULT ((0)) NOT NULL,
    [LocalSubscriptionStatusID]        INT              CONSTRAINT [DF_SubscriptionRiskManagement_LocalSubscriptionStatusID] DEFAULT ((0)) NOT NULL,
    [PayPalSubscriptionStatusID]       INT              CONSTRAINT [DF_SubscriptionRiskManagement_PayPalSubscriptionStatusID] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                      DATETIME         NOT NULL,
    [LinkID]                           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionRiskManagement] PRIMARY KEY CLUSTERED ([SubscriptionRiskManagementID] ASC) WITH (FILLFACTOR = 90)
);


GO

