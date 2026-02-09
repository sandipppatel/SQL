CREATE TABLE [dbo].[CandidateGenderTxn] (
    [CandidateGenderTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [GenderID]             INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateGenderTxn] PRIMARY KEY CLUSTERED ([CandidateGenderTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

