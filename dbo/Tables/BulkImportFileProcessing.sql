CREATE TABLE [dbo].[BulkImportFileProcessing] (
    [ProcessingFileID]  INT              IDENTITY (1, 1) NOT NULL,
    [FilePath]          NVARCHAR (2000)  NULL,
    [FileStatus]        VARCHAR (50)     NULL,
    [DateTime ]         DATETIME         NULL,
    [BucketFileID]      VARCHAR (250)    NULL,
    [CandidateID]       INT              NULL,
    [Message]           NVARCHAR (2000)  NULL,
    [UploadStatus]      VARCHAR (250)    NULL,
    [CompanyID]         INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [SupportProviderID] INT              NULL,
    PRIMARY KEY CLUSTERED ([ProcessingFileID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [IX_BulkImportFileProcessing_OlnyCandidateID]
    ON [dbo].[BulkImportFileProcessing]([CandidateID] ASC)
    INCLUDE([FileStatus], [BucketFileID], [Message]) WHERE ([CandidateID]<>(0));


GO

