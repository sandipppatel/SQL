CREATE TABLE [dbo].[SubscriptionReviseTxn] (
    [SubscriptionReviseTxnID]                  INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionStatusID]                     INT              NOT NULL,
    [SubscriptionEmployerTxnID]                INT              NOT NULL,
    [PreviousSubscriptionEmployerTxnHistoryID] INT              NOT NULL,
    [PreviousPayPalPlanID]                     VARCHAR (150)    NULL,
    [PreviousSubscriptionEmployerID]           INT              CONSTRAINT [DF_SubscriptionReviseTxn_PreviousSubscriptionEmployerID] DEFAULT ((0)) NOT NULL,
    [NewSubscriptionEmployerTxnHistoryID]      INT              NULL,
    [SubscriptionId]                           VARCHAR (200)    NOT NULL,
    [NewSubscriptionPlanID]                    INT              NOT NULL,
    [BaToken]                                  VARCHAR (1000)   NULL,
    [Token]                                    VARCHAR (1000)   NULL,
    [CreatedDate]                              DATETIME         NOT NULL,
    [CreatedBy]                                INT              NOT NULL,
    [UpdatedDate]                              DATETIME         NULL,
    [UpdatedBy]                                INT              NULL,
    [LinkID]                                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionReviseTxn] PRIMARY KEY CLUSTERED ([SubscriptionReviseTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

