CREATE TABLE [dbo].[CampaignEmailSentMaster] (
    [CampaignEmailSentID]   INT              IDENTITY (1, 1) NOT NULL,
    [CampaignSentTxnID]     INT              NOT NULL,
    [CampaignContactID]     INT              NULL,
    [EmailTo]               VARCHAR (MAX)    NOT NULL,
    [EmailSubject]          VARCHAR (MAX)    NOT NULL,
    [EmailBody]             VARCHAR (MAX)    NOT NULL,
    [SentDate]              DATETIME         NOT NULL,
    [SentBy]                INT              NOT NULL,
    [CampaignEmailReadDate] DATETIME         NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignEmailSentMaster] PRIMARY KEY CLUSTERED ([CampaignEmailSentID] ASC) WITH (FILLFACTOR = 90)
);


GO

