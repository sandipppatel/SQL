CREATE TABLE [dbo].[RequirementProcessTxn] (
    [RequirementProcessTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [JobCollectionID]         INT              NOT NULL,
    [IsProcess]               BIT              NOT NULL,
    [CreatedBy]               INT              NOT NULL,
    [CreatedDate]             DATETIME         NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementProcessTxn] PRIMARY KEY CLUSTERED ([RequirementProcessTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementProcessTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'Relation in SourceAbled Database jobcollection Table', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'RequirementProcessTxn', @level2type = N'COLUMN', @level2name = N'JobCollectionID';


GO

