CREATE TABLE [dbo].[Cms_CampaignAuditTrail] (
    [AuditId]    INT            IDENTITY (1, 1) NOT NULL,
    [UserId]     INT            NULL,
    [Action]     NVARCHAR (100) NULL,
    [EntityType] NVARCHAR (50)  NULL,
    [EntityId]   INT            NULL,
    [Timestamp]  DATETIME       DEFAULT (getdate()) NULL,
    [Details]    NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([AuditId] ASC),
    FOREIGN KEY ([UserId]) REFERENCES [dbo].[Cms_CampaignUsers] ([UserId])
);


GO

