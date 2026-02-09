CREATE TABLE [dbo].[ClientMaptoScrapingCompany] (
    [ClientMaptoScrapingCompanyID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                     INT              NOT NULL,
    [JobScrapingCompanyID]         INT              NOT NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientMaptoScrapingCompanyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_ClientMaptoScrapingCompany_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_ClientMaptoScrapingCompany_JobScrapingCompany] FOREIGN KEY ([JobScrapingCompanyID]) REFERENCES [dbo].[JobScrapingCompany] ([JobScrapingCompanyID])
);


GO

