CREATE TABLE [dbo].[SubscriptionEmployerTxn] (
    [SubscriptionEmployerTxnID]  INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionPlanID]         INT              NULL,
    [EmployerID]                 INT              NOT NULL,
    [MaxEmailSubscription]       INT              NOT NULL,
    [MaxEmailRegister]           INT              NOT NULL,
    [UsedAutomaticIndicator]     INT              NOT NULL,
    [UsedEmailRegister]          INT              NOT NULL,
    [IsSubscribeForEmailUpdates] BIT              CONSTRAINT [DF_SubscriptionEmployerTxn_IsSubscribeForEmailUpdates] DEFAULT ((0)) NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [IsEmailSubscribe]           BIT              CONSTRAINT [DF_SubscriptionEmployerTxn_IsEmailSubscribe] DEFAULT ((0)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionEmployerTxn] PRIMARY KEY CLUSTERED ([SubscriptionEmployerTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionEmployerTxn_SubscriptionPlan] FOREIGN KEY ([SubscriptionPlanID]) REFERENCES [dbo].[SubscriptionPlan] ([SubscriptionPlanID])
);


GO

