CREATE TABLE [dbo].[ArtieRankingRequirementAttempts] (
    [ArtieRankingRequirementAttemptID] INT      IDENTITY (1, 1) NOT NULL,
    [RequirementID]                    INT      NOT NULL,
    [AttemptCount]                     INT      NULL,
    [CreatedDate]                      DATETIME NOT NULL,
    [ModifiedDate]                     DATETIME NULL,
    [SourceID]                         INT      NULL,
    PRIMARY KEY CLUSTERED ([ArtieRankingRequirementAttemptID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [IX_ArtieRankingRequirementAttempts_RequirementID]
    ON [dbo].[ArtieRankingRequirementAttempts]([RequirementID] ASC) WITH (FILLFACTOR = 90);


GO

