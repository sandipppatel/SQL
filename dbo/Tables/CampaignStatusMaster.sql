CREATE TABLE [dbo].[CampaignStatusMaster] (
    [CampaignStatusID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [CampaignStatusName] VARCHAR (100)    NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CampaignStatusMaster_IsActive] DEFAULT ((1)) NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignStatusMaster] PRIMARY KEY CLUSTERED ([CampaignStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

