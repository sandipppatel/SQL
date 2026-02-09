CREATE TABLE [dbo].[SubscriptionPlanTxn] (
    [SubscriptionPlanTxnID]   INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionPlanID]      INT              NOT NULL,
    [MaxUniqueJob]            INT              NOT NULL,
    [IsUniqueJobCarryForward] BIT              NOT NULL,
    [MaxEmailSubscription]    INT              NOT NULL,
    [MaxEmailRegister]        INT              NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionPlanTxn] PRIMARY KEY CLUSTERED ([SubscriptionPlanTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionPlanTxn_SubscriptionPlan] FOREIGN KEY ([SubscriptionPlanID]) REFERENCES [dbo].[SubscriptionPlan] ([SubscriptionPlanID])
);


GO

