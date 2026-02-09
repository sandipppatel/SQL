CREATE TABLE [dbo].[SubscriptionStatus] (
    [SubscriptionStatusID] INT              IDENTITY (1, 1) NOT NULL,
    [Staus]                VARCHAR (50)     NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionStatus] PRIMARY KEY CLUSTERED ([SubscriptionStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

