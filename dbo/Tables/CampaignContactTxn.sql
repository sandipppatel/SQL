CREATE TABLE [dbo].[CampaignContactTxn] (
    [CampaignContactID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]        INT              NOT NULL,
    [ContactID]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [IsActive]          BIT              CONSTRAINT [DF_CampaignContactTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignContactTxn] PRIMARY KEY CLUSTERED ([CampaignContactID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CampaignContactTxn_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID]),
    CONSTRAINT [FK_CampaignContactTxn_ContactMaster] FOREIGN KEY ([ContactID]) REFERENCES [dbo].[ContactMaster] ([ContactID])
);


GO

