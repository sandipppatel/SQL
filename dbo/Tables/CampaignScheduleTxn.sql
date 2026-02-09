CREATE TABLE [dbo].[CampaignScheduleTxn] (
    [CampaignScheduleID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]         INT              NOT NULL,
    [ScheduleDateTime]   DATETIME         NOT NULL,
    [CreatedDate]        DATETIME         NOT NULL,
    [CreatedBy]          INT              NOT NULL,
    [ModifiedDate]       DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CampaignScheduleTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [TimeZone]           VARCHAR (100)    NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignScheduleTxn] PRIMARY KEY CLUSTERED ([CampaignScheduleID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CampaignScheduleTxn_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID])
);


GO

