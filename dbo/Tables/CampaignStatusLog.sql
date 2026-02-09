CREATE TABLE [dbo].[CampaignStatusLog] (
    [CampaignStatusLogID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]          INT              NOT NULL,
    [CampaignStatusID]    TINYINT          NOT NULL,
    [ModifiedDate]        DATETIME         NOT NULL,
    [ModifiedBy]          INT              NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignStatusLog] PRIMARY KEY CLUSTERED ([CampaignStatusLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CampaignStatusLog_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID]),
    CONSTRAINT [FK_CampaignStatusLog_CampaignStatusLog] FOREIGN KEY ([CampaignStatusID]) REFERENCES [dbo].[CampaignStatusMaster] ([CampaignStatusID])
);


GO

