CREATE TABLE [dbo].[Cms_CampaignErrorLogs] (
    [ErrorId]      INT            IDENTITY (1, 1) NOT NULL,
    [Module]       NVARCHAR (100) NULL,
    [ErrorMessage] NVARCHAR (MAX) NULL,
    [StackTrace]   NVARCHAR (MAX) NULL,
    [LoggedAt]     DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([ErrorId] ASC)
);


GO

