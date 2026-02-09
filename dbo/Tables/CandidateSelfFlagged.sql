CREATE TABLE [dbo].[CandidateSelfFlagged] (
    [CandidateSelfFlaggedID] INT      IDENTITY (1, 1) NOT NULL,
    [CandidateID]            INT      NOT NULL,
    [FlagID]                 INT      NOT NULL,
    [CreatedDate]            DATETIME DEFAULT (getdate()) NOT NULL
);


GO

