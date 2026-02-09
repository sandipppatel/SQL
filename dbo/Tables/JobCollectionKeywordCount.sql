CREATE TABLE [dbo].[JobCollectionKeywordCount] (
    [JobCollectionKeywordCountID] INT              IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]             INT              NULL,
    [CountInJobTitle]             INT              NULL,
    [CountInJobDesc]              INT              NULL,
    [CreatedDate]                 DATETIME         NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobCollectionJAIConfig] PRIMARY KEY CLUSTERED ([JobCollectionKeywordCountID] ASC) WITH (FILLFACTOR = 90)
);


GO

