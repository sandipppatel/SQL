CREATE TABLE [dbo].[CamapignScheduleTxnForService] (
    [CamapignScheduleTxnForServiceID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]                      INT              NOT NULL,
    [ScheduleDateTime]                DATETIME         NOT NULL,
    [CreatedDate]                     DATETIME         NOT NULL,
    [CreatedBy]                       INT              NOT NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [ModifiedBy]                      INT              NULL,
    [IsActive]                        BIT              NOT NULL,
    [TimeZone]                        VARCHAR (100)    NULL,
    [IsScheduled]                     BIT              CONSTRAINT [DF_CamapignScheduleTxnForService_IsScheduled] DEFAULT ((0)) NOT NULL,
    [IsProcessed]                     INT              CONSTRAINT [DF_CamapignScheduleTxnForService_IsProcessed] DEFAULT ((0)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CamapignScheduleTxnForService] PRIMARY KEY CLUSTERED ([CamapignScheduleTxnForServiceID] ASC) WITH (FILLFACTOR = 90)
);


GO

