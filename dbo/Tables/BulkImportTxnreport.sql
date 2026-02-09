CREATE TABLE [dbo].[BulkImportTxnreport] (
    [TxnreportID]      INT              IDENTITY (1, 1) NOT NULL,
    [TotalParsedFiles] INT              NULL,
    [TotalErrors]      INT              NULL,
    [SourcePortal]     NVARCHAR (100)   NULL,
    [ReportJSON]       NVARCHAR (MAX)   NULL,
    [Userid]           INT              NULL,
    [StartDate]        DATETIME         NULL,
    [EndDate]          DATETIME         NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([TxnreportID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([Userid]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

