CREATE TABLE [dbo].[RequirementSourceTxn] (
    [SourceTxnID]   INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NOT NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [SourceText]    VARCHAR (50)     NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSourceTxn] PRIMARY KEY CLUSTERED ([SourceTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

