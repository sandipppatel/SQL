CREATE TABLE [dbo].[RequirementCollectionTxn] (
    [RequirementCollectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]              INT              NOT NULL,
    [JobCollectionID]            INT              NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

