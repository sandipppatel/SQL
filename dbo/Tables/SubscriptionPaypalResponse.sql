CREATE TABLE [dbo].[SubscriptionPaypalResponse] (
    [SubscriptionPaypalResponselD] INT              IDENTITY (1, 1) NOT NULL,
    [OrderID]                      VARCHAR (100)    NOT NULL,
    [SubscriptionID]               VARCHAR (100)    NOT NULL,
    [FacilitatorAccessToken]       VARCHAR (500)    NOT NULL,
    [CreatedDate]                  DATETIME         NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionPaypalResponse] PRIMARY KEY CLUSTERED ([SubscriptionPaypalResponselD] ASC) WITH (FILLFACTOR = 90)
);


GO

