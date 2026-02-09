CREATE TABLE [dbo].[Replica_CampaignEmailAttachmentTxn] (
    [CampaignEmailAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignSentTxnID]         INT              NOT NULL,
    [CampaignAttachmentID]      INT              NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Replica_CampaignEmailAttachmentTxn] PRIMARY KEY CLUSTERED ([CampaignEmailAttachmentID] ASC) WITH (FILLFACTOR = 90)
);


GO

