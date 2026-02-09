CREATE TABLE [dbo].[nexiCandidateMatches] (
    [MatchID]         INT        IDENTITY (1, 1) NOT NULL,
    [RequirementID]   INT        NOT NULL,
    [CandidateID]     INT        NOT NULL,
    [SimilarityScore] FLOAT (53) NOT NULL,
    [MatchedAt]       DATETIME   DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([MatchID] ASC),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[nexiJobRequirements] ([RequirementID])
);


GO

