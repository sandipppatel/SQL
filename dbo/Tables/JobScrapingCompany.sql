CREATE TABLE [dbo].[JobScrapingCompany] (
    [Company]              NVARCHAR (255)   NULL,
    [FileName]             NVARCHAR (255)   NULL,
    [AuthToken]            NVARCHAR (255)   NULL,
    [URL]                  NVARCHAR (255)   NULL,
    [FilePath]             NVARCHAR (255)   NULL,
    [FileSize]             NVARCHAR (255)   NULL,
    [DateUpdated]          DATETIME         NULL,
    [IsActive]             BIT              NULL,
    [JobScrapingCompanyID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([JobScrapingCompanyID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [IX_JobScrapingCompany_Company]
    ON [dbo].[JobScrapingCompany]([Company] ASC)
    INCLUDE([JobScrapingCompanyID]);


GO

