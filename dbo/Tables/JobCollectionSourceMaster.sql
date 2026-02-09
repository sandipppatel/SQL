CREATE TABLE [dbo].[JobCollectionSourceMaster] (
    [JobCollectionSourceID] INT           IDENTITY (1, 1) NOT NULL,
    [SourceText]            VARCHAR (100) NULL,
    [CreatedDate]           DATETIME      DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([JobCollectionSourceID] ASC)
);


GO

