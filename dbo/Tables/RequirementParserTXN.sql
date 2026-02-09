CREATE TABLE [dbo].[RequirementParserTXN] (
    [RequirementParserTXNID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]          INT              NULL,
    [TXNTime]                DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementParserTXNID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [iX_RequirementID]
    ON [dbo].[RequirementParserTXN]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO

