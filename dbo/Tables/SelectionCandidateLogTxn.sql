CREATE TABLE [dbo].[SelectionCandidateLogTxn] (
    [SelectionCandidateLogTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]                INT              NOT NULL,
    [OldCandidateID]             INT              NOT NULL,
    [CandidateMergeTxnID]        INT              NOT NULL,
    [CreatedBy]                  INT              NULL,
    [CreatedDate]                DATETIME         NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionCandidateLogTxn] PRIMARY KEY CLUSTERED ([SelectionCandidateLogTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_SelectionCandidateLogTxn_CandidateMergeTxn] FOREIGN KEY ([CandidateMergeTxnID]) REFERENCES [dbo].[CandidateMergeTxn] ([CandidateMergeTxnID])
);


GO

