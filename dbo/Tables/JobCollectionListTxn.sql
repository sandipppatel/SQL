CREATE TABLE [dbo].[JobCollectionListTxn] (
    [JobCollectionListTxnID] INT      IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]        INT      NOT NULL,
    [CreatedDate]            DATETIME DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([JobCollectionListTxnID] ASC),
    CONSTRAINT [UQ_JobCollectionID] UNIQUE NONCLUSTERED ([JobCollectionID] ASC)
);


GO

