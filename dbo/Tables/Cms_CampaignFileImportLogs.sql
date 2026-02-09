CREATE TABLE [dbo].[Cms_CampaignFileImportLogs] (
    [ImportId]     INT            IDENTITY (1, 1) NOT NULL,
    [FileName]     NVARCHAR (255) NULL,
    [ImportedAt]   DATETIME       DEFAULT (getdate()) NULL,
    [TotalRecords] INT            NULL,
    [SuccessCount] INT            NULL,
    [FailureCount] INT            NULL,
    [LogDetails]   NVARCHAR (MAX) NULL,
    PRIMARY KEY CLUSTERED ([ImportId] ASC)
);


GO

