CREATE TABLE [dbo].[RequirementEmailLog] (
    [TxnID]         INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NOT NULL,
    [IsInserted]    BIT              NOT NULL,
    [IsMailSent]    BIT              NOT NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementEmailLog] PRIMARY KEY CLUSTERED ([TxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementEmailLog_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

