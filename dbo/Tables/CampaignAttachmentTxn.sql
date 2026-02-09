CREATE TABLE [dbo].[CampaignAttachmentTxn] (
    [CampaignAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CampaignID]           INT              NOT NULL,
    [AttachmentName]       VARCHAR (300)    NOT NULL,
    [AttachedDocument]     VARBINARY (MAX)  NOT NULL,
    [AttachmentExtension]  VARCHAR (10)     NOT NULL,
    [AttachmentType]       VARCHAR (100)    NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         NOT NULL,
    [IsActive]             BIT              CONSTRAINT [DF_CampaignAttachmentTxn_IsActive] DEFAULT ((1)) NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CampaignAttachmentTxn] PRIMARY KEY CLUSTERED ([CampaignAttachmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CampaignAttachmentTxn_CampaignMaster] FOREIGN KEY ([CampaignID]) REFERENCES [dbo].[CampaignMaster] ([CampaignID])
);


GO

