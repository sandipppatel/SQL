CREATE TABLE [dbo].[ARTIETXN] (
    [ARTIETXNID]      INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]   INT              NULL,
    [ResumeMatchFlag] BIT              NULL,
    [ARTIEScoreFlag]  BIT              NULL,
    [TXNTime]         DATETIME         NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ARTIETXNID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

