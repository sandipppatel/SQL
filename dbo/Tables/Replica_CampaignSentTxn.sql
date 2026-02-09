CREATE TABLE [dbo].[Replica_CampaignSentTxn] (
    [CampaignSentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]        INT              NOT NULL,
    [SentDateTime]      DATETIME         NOT NULL,
    [IsProcessed]       BIT              NOT NULL,
    [CampaignStatusID]  INT              NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [IsActive]          BIT              NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Replica_CampaignSentTxn] PRIMARY KEY CLUSTERED ([CampaignSentTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

