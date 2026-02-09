CREATE TABLE [dbo].[RequirementDescTxn] (
    [RequirementDescTxnID]   INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [RequirementDescription] VARCHAR (MAX)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementDescTxn] PRIMARY KEY CLUSTERED ([RequirementDescTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementDescTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

