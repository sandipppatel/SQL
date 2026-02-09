CREATE TABLE [dbo].[RequirementPriorityTxn] (
    [RequirementPriorityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]            INT              NOT NULL,
    [PriorityID]               INT              NOT NULL,
    [IsSearchPriority]         BIT              CONSTRAINT [DF_RequirementPriorityTxn_IsSearchPriority] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPriorityTxn] PRIMARY KEY CLUSTERED ([RequirementPriorityTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementPriorityTxn_PriorityMaster] FOREIGN KEY ([PriorityID]) REFERENCES [dbo].[PriorityMaster] ([PriorityID])
);


GO

