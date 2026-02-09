CREATE TABLE [dbo].[CandidateDisabilityTxn] (
    [CandidateDisabilityTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [DisabilityID]             INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateDisabilityTxn] PRIMARY KEY CLUSTERED ([CandidateDisabilityTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([DisabilityID]) REFERENCES [dbo].[DisabilityMaster] ([DisabilityID]),
    FOREIGN KEY ([DisabilityID]) REFERENCES [dbo].[DisabilityMaster] ([DisabilityID])
);


GO

