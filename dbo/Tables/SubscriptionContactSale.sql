CREATE TABLE [dbo].[SubscriptionContactSale] (
    [SubscriptionContactSaleID] INT              IDENTITY (1, 1) NOT NULL,
    [UserId]                    INT              NOT NULL,
    [ContactUsCategoryID]       INT              NOT NULL,
    [Comments]                  VARCHAR (2000)   NOT NULL,
    [CreatedDate]               DATETIME         NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [ModifiedDate]              DATETIME         NULL,
    [ModifiedBy]                INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionContactSale] PRIMARY KEY CLUSTERED ([SubscriptionContactSaleID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscriptionContactSale_ContactUsCategory] FOREIGN KEY ([ContactUsCategoryID]) REFERENCES [dbo].[ContactUsCategory] ([ContactUsCategoryID])
);


GO

