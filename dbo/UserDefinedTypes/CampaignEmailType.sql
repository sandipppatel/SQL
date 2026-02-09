CREATE TYPE [dbo].[CampaignEmailType] AS TABLE (
    [RowID]             INT           NOT NULL,
    [CampaignContactID] INT           NOT NULL,
    [EmailTo]           VARCHAR (MAX) NULL,
    [EmailSubject]      VARCHAR (MAX) NULL,
    [EmailBody]         VARCHAR (MAX) NULL);


GO

