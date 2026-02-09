CREATE TABLE [dbo].[CandidateCategoryTxn] (
    [CandidateCategoryTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [CandidateCategoryMasterID] INT              NOT NULL,
    [CandidateID]               INT              NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCategoryTxn] PRIMARY KEY CLUSTERED ([CandidateCategoryTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateCategoryTxn_CandidateCategoryMaster] FOREIGN KEY ([CandidateCategoryMasterID]) REFERENCES [dbo].[CandidateCategoryMaster] ([CandidateCategoryMasterID]),
    CONSTRAINT [FK_CandidateCategoryTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

