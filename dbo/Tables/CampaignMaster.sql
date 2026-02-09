CREATE TABLE [dbo].[CampaignMaster] (
    [CampaignID]               INT              IDENTITY (1, 1) NOT NULL,
    [CampaignName]             VARCHAR (200)    NOT NULL,
    [CampaignSubject]          VARCHAR (300)    NOT NULL,
    [SenderID]                 INT              NOT NULL,
    [HeaderTemplateID]         INT              NULL,
    [FooterTemplateID]         INT              NULL,
    [IsIncludeUnsubscribeLink] BIT              NULL,
    [IsIncludeReaccuring]      BIT              NULL,
    [CampaignBody]             VARCHAR (MAX)    NULL,
    [IsActive]                 BIT              CONSTRAINT [DF_CampaignMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignMaster] PRIMARY KEY CLUSTERED ([CampaignID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CampaignMaster_FooterTemplateMaster] FOREIGN KEY ([FooterTemplateID]) REFERENCES [dbo].[FooterTemplateMaster] ([FooterTemplateID]),
    CONSTRAINT [FK_CampaignMaster_HeaderTemplateMaster] FOREIGN KEY ([HeaderTemplateID]) REFERENCES [dbo].[HeaderTemplateMaster] ([HeaderTemplateID]),
    CONSTRAINT [FK_CampaignMaster_SenderMaster] FOREIGN KEY ([SenderID]) REFERENCES [dbo].[SenderMaster] ([SenderID])
);


GO

