CREATE TABLE [dbo].[Cms_CampaignAudience] (
    [AudienceId]        INT            IDENTITY (1, 1) NOT NULL,
    [FirstName]         NVARCHAR (100) NULL,
    [LastName]          NVARCHAR (100) NULL,
    [Email]             NVARCHAR (255) NULL,
    [Phone]             NVARCHAR (20)  NULL,
    [Location]          NVARCHAR (100) NULL,
    [Skills]            NVARCHAR (500) NULL,
    [Source]            NVARCHAR (50)  NULL,
    [IsSubscribedEmail] BIT            DEFAULT ((1)) NULL,
    [IsSubscribedSMS]   BIT            DEFAULT ((1)) NULL,
    [CreatedAt]         DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([AudienceId] ASC)
);


GO

