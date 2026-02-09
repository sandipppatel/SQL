CREATE TABLE [dbo].[CandidateResumeAIParsedTxn] (
    [CandidateResumeAIParsedID] INT IDENTITY (1, 1) NOT NULL,
    [CandidateID]               INT NOT NULL,
    [IsUsedAI3]                 BIT DEFAULT ((1)) NOT NULL,
    PRIMARY KEY CLUSTERED ([CandidateResumeAIParsedID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateResumeAIParsedTxn_CandidateId]
    ON [dbo].[CandidateResumeAIParsedTxn]([CandidateID] ASC) WITH (FILLFACTOR = 90);


GO

