CREATE TABLE [dbo].[CandidateMigrateTxn] (
    [CandidateMigrateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [IsMoved]               BIT              CONSTRAINT [DF_CandidateMigrateTxn_IsMoved] DEFAULT ((0)) NOT NULL,
    [CreatedDate]           DATETIME         CONSTRAINT [DF_CandidateMigrateTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [MovedDate]             DATETIME         NULL,
    [SACandidateID]         INT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [SPCandidateID]         INT              NULL,
    CONSTRAINT [PK_CandidateMigrateTxn] PRIMARY KEY CLUSTERED ([CandidateMigrateTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateMigrateTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

