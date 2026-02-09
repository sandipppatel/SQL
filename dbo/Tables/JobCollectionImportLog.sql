CREATE TABLE [dbo].[JobCollectionImportLog] (
    [JobCollectionImportLogID] INT           IDENTITY (1, 1) NOT NULL,
    [Range]                    VARCHAR (100) NULL,
    [DateTime]                 DATETIME      NULL,
    [LoopingNo]                INT           NULL,
    PRIMARY KEY CLUSTERED ([JobCollectionImportLogID] ASC)
);


GO

