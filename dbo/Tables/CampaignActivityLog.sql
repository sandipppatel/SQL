CREATE TABLE [dbo].[CampaignActivityLog] (
    [CampaignActivityLogID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]            INT              NOT NULL,
    [CampaignStatusID]      TINYINT          NULL,
    [ModifiedBy]            INT              NOT NULL,
    [ModifiedDate]          DATETIME         NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CamapignActivityLog] PRIMARY KEY CLUSTERED ([CampaignActivityLogID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CamapignActivityLog_UserMaster] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_CampaignActivityLog_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID]),
    CONSTRAINT [FK_CampaignActivityLog_CampaignStatusMaster] FOREIGN KEY ([CampaignStatusID]) REFERENCES [dbo].[CampaignStatusMaster] ([CampaignStatusID])
);


GO

