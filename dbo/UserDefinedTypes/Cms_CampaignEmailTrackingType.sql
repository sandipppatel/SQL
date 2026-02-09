CREATE TYPE [dbo].[Cms_CampaignEmailTrackingType] AS TABLE (
    [CampaignId]     INT            NULL,
    [AudienceId]     INT            NULL,
    [EventType]      NVARCHAR (50)  NULL,
    [EventTimestamp] DATETIME       NULL,
    [MessageSid]     NVARCHAR (255) NULL,
    [Details]        NVARCHAR (MAX) NULL);


GO

