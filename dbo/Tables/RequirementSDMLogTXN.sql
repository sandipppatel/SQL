CREATE TABLE [dbo].[RequirementSDMLogTXN] (
    [RequirementSDMLogTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]          INT              NULL,
    [OldSDMID]               INT              NULL,
    [NewSDMID]               INT              NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSDMLogTXN] PRIMARY KEY CLUSTERED ([RequirementSDMLogTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

