CREATE TABLE [dbo].[CampaignContactListTxn] (
    [CampaignContactListID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]            INT              NOT NULL,
    [ContactListID]         INT              NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [CreatedDate]           DATETIME         NOT NULL,
    [IsActive]              BIT              CONSTRAINT [DF_CampaignContactListTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignContactListTxn] PRIMARY KEY CLUSTERED ([CampaignContactListID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CampaignContactListTxn_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID]),
    CONSTRAINT [FK_CampaignContactListTxn_ContactListMaster] FOREIGN KEY ([ContactListID]) REFERENCES [dbo].[ContactListMaster] ([ContactListID])
);


GO

