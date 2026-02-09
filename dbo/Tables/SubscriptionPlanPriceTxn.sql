CREATE TABLE [dbo].[SubscriptionPlanPriceTxn] (
    [SubscriptionPlanPriceTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionPlanID]         INT              NOT NULL,
    [CurrnacyCode]               VARCHAR (10)     NOT NULL,
    [PriceValue]                 DECIMAL (9, 2)   NOT NULL,
    [AffectedDateUtc]            DATETIME         NOT NULL,
    [EndDateUtc]                 DATETIME         NULL,
    [IsActive]                   BIT              NOT NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [CreatedBy]                  INT              NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionPlanPriceTxn] PRIMARY KEY CLUSTERED ([SubscriptionPlanPriceTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionPlanPriceTxn_SubscriptionPlan] FOREIGN KEY ([SubscriptionPlanID]) REFERENCES [dbo].[SubscriptionPlan] ([SubscriptionPlanID])
);


GO

