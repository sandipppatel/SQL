CREATE TABLE [dbo].[Cms_AudiencePreferences] (
    [PreferenceId]  INT           IDENTITY (1, 1) NOT NULL,
    [AudienceId]    INT           NULL,
    [EmailOptIn]    BIT           DEFAULT ((1)) NULL,
    [SMSOptIn]      BIT           DEFAULT ((1)) NULL,
    [PreferredTime] NVARCHAR (50) NULL,
    [Frequency]     NVARCHAR (50) NULL,
    [CreatedAt]     DATETIME      DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([PreferenceId] ASC),
    FOREIGN KEY ([AudienceId]) REFERENCES [dbo].[Cms_CampaignAudience] ([AudienceId])
);


GO

