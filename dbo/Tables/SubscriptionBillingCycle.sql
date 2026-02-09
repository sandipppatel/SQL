CREATE TABLE [dbo].[SubscriptionBillingCycle] (
    [SubscriptionBillingCycleID] INT              IDENTITY (1, 1) NOT NULL,
    [SubscriptionPlanID]         INT              NOT NULL,
    [IntervalUnit]               VARCHAR (50)     NOT NULL,
    [IntervalCount]              INT              NOT NULL,
    [TenureType]                 VARCHAR (50)     NOT NULL,
    [Sequence]                   INT              NOT NULL,
    [TotalCycles]                INT              CONSTRAINT [DF_SubscriptionBillingCycle_TotalCycles] DEFAULT ((0)) NOT NULL,
    [IsActive]                   BIT              NOT NULL,
    [DeactiveDate]               DATETIME         NULL,
    [CreatedBy]                  INT              NOT NULL,
    [CreatedDate]                DATETIME         NOT NULL,
    [ModifiedBy]                 INT              NULL,
    [ModifiedDate]               DATETIME         NULL,
    [CompanyID]                  INT              NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SchemeMaster] PRIMARY KEY CLUSTERED ([SubscriptionBillingCycleID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionBillingCycle_SubscriptionPlan] FOREIGN KEY ([SubscriptionPlanID]) REFERENCES [dbo].[SubscriptionPlan] ([SubscriptionPlanID])
);


GO

