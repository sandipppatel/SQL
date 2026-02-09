CREATE TABLE [dbo].[Cms_CampaignAutomationLogs] (
    [LogId]      INT            IDENTITY (1, 1) NOT NULL,
    [JobName]    NVARCHAR (100) NULL,
    [ExecutedAt] DATETIME       DEFAULT (getdate()) NULL,
    [Status]     NVARCHAR (20)  NULL,
    [Details]    NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([LogId] ASC)
);


GO

