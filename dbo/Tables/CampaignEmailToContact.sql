CREATE TABLE [dbo].[CampaignEmailToContact] (
    [CampaignEmailToContactID] INT              NULL,
    [SenderID]                 INT              NULL,
    [ContactID]                INT              NULL,
    [ContactEmail]             VARCHAR (MAX)    NULL,
    [EmailBody]                VARCHAR (MAX)    NULL,
    [EmailSendDate]            DATETIME         NULL,
    [UserID]                   INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL
);


GO

