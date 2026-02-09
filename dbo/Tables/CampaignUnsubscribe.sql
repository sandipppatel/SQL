CREATE TABLE [dbo].[CampaignUnsubscribe] (
    [CampaignUnsubscribeID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]            INT              NOT NULL,
    [ContactID]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignUnsubscribe] PRIMARY KEY CLUSTERED ([CampaignUnsubscribeID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CampaignUnsubscribe_ContactMaster] FOREIGN KEY ([ContactID]) REFERENCES [dbo].[ContactMaster] ([ContactID])
);


GO

