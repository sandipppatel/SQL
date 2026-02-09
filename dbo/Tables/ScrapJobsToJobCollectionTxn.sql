CREATE TABLE [dbo].[ScrapJobsToJobCollectionTxn] (
    [ScrapJobsToJobCollectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ScrapJobsID]                   INT              NOT NULL,
    [JobCollectionID]               INT              NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ScrapJobsToJobCollectionTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

