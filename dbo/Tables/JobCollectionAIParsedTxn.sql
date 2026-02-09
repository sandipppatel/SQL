CREATE TABLE [dbo].[JobCollectionAIParsedTxn] (
    [JobCollectionAIParsedID] INT IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]         INT NOT NULL,
    [SourceID]                INT NOT NULL,
    PRIMARY KEY CLUSTERED ([JobCollectionAIParsedID] ASC) WITH (FILLFACTOR = 85)
);


GO

