CREATE TABLE [dbo].[CandidateCampaignEmail] (
    [CampaignID]  INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID] INT              NOT NULL,
    [EmailBody]   VARCHAR (MAX)    NOT NULL,
    [SendDate]    DATETIME         NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCampaignEmail] PRIMARY KEY CLUSTERED ([CampaignID] ASC) WITH (FILLFACTOR = 90)
);


GO

