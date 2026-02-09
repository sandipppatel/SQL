CREATE TABLE [dbo].[Cms_CampaignApproval] (
    [ApprovalId]     INT            IDENTITY (1, 1) NOT NULL,
    [CampaignId]     INT            NOT NULL,
    [ApprovedBy]     NVARCHAR (100) NOT NULL,
    [ApprovalDate]   DATETIME       NOT NULL,
    [ApprovalStatus] NVARCHAR (50)  NOT NULL,
    [ApprovedDate]   DATETIME       NULL,
    CONSTRAINT [PK_Cms_CampaignApproval] PRIMARY KEY CLUSTERED ([ApprovalId] ASC),
    CONSTRAINT [FK_Cms_CampaignApproval_Cms_Campaigns] FOREIGN KEY ([CampaignId]) REFERENCES [dbo].[Cms_Campaigns] ([CampaignId])
);


GO

