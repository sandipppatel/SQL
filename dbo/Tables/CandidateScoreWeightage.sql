CREATE TABLE [dbo].[CandidateScoreWeightage] (
    [CandidateSWID] INT           IDENTITY (1, 1) NOT NULL,
    [Weightage]     VARCHAR (100) NULL,
    [Score]         INT           NULL,
    PRIMARY KEY CLUSTERED ([CandidateSWID] ASC) WITH (FILLFACTOR = 85)
);


GO

