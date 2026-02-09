CREATE TABLE [dbo].[SubscriptionPlan] (
    [SubscriptionPlanID]    INT              NOT NULL,
    [PlanStatusID]          INT              NOT NULL,
    [DisplayPlanName]       VARCHAR (100)    NOT NULL,
    [PayPalPlanName]        VARCHAR (100)    NOT NULL,
    [SubscriptionProductId] VARCHAR (150)    NOT NULL,
    [PaypalPlanID]          VARCHAR (150)    NOT NULL,
    [Description]           VARCHAR (2000)   NOT NULL,
    [UsageType]             VARCHAR (50)     NOT NULL,
    [IsQuantitySupported]   BIT              CONSTRAINT [DF_SubscriptionPlan_IsQuantitySupported] DEFAULT ((0)) NOT NULL,
    [SortIndex]             INT              CONSTRAINT [DF_SubscriptionPlan_SortIndex] DEFAULT ((0)) NOT NULL,
    [IsMostPopular]         BIT              CONSTRAINT [DF_SubscriptionPlan_IsMostPopular] DEFAULT ((0)) NOT NULL,
    [PlanLevel]             INT              CONSTRAINT [DF_SubscriptionPlan_PlanLevel] DEFAULT ((0)) NOT NULL,
    [IsActive]              BIT              NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_SubscriptionPlan_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [CompanyID]             INT              NOT NULL,
    [IsAddons]              BIT              CONSTRAINT [DF_SubscriptionPlan_IsAddons] DEFAULT ((0)) NOT NULL,
    [MaxAutomaticIndicator] INT              CONSTRAINT [DF_SubscriptionPlan_MaxAutomaticIndicator] DEFAULT ((0)) NOT NULL,
    [MaxEmailRegister]      INT              CONSTRAINT [DF_SubscriptionPlan_MaxEmailRegister] DEFAULT ((0)) NOT NULL,
    [IsAccessJAI_LAI]       BIT              CONSTRAINT [DF_SubscriptionPlan_IsAccessJAI_LAI] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionPlan] PRIMARY KEY CLUSTERED ([SubscriptionPlanID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionPlan_PlanStatusMaster] FOREIGN KEY ([PlanStatusID]) REFERENCES [dbo].[PlanStatusMaster] ([PlanStatusID])
);


GO

