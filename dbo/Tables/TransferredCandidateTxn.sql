CREATE TABLE [dbo].[TransferredCandidateTxn] (
    [TranferredCandidateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [OldMultipleSelectionID]   INT              NOT NULL,
    [NewMultipleSelectionID]   INT              NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([TranferredCandidateTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

