CREATE TABLE [dbo].[ImportedRequirementScoreCollection] (
    [ImportedRequirementScoreCollectionID] INT              IDENTITY (1, 1) NOT NULL,
    [ImportedRequirementID]                INT              NOT NULL,
    [JAI]                                  DECIMAL (5, 2)   NULL,
    [LAI]                                  DECIMAL (5, 2)   NULL,
    [ScoreDate]                            DATETIME         NOT NULL,
    [ScoreBy]                              INT              NOT NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKImportedRequirementScoreCollection] PRIMARY KEY CLUSTERED ([ImportedRequirementScoreCollectionID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ImportedRequirementScoreCollection_ImportedRequirement] FOREIGN KEY ([ImportedRequirementID]) REFERENCES [dbo].[ImportedRequirement] ([ImportedRequirementID])
);


GO

