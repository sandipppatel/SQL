CREATE TABLE [dbo].[JobCollectionScore] (
    [JobCollectionScoreID] INT              IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]      INT              NOT NULL,
    [PAI]                  DECIMAL (5, 2)   NULL,
    [EAI]                  DECIMAL (5, 2)   NULL,
    [DAI]                  DECIMAL (5, 2)   NULL,
    [LAI]                  DECIMAL (5, 2)   NULL,
    [ScoreDate]            DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobCollectionScore] PRIMARY KEY CLUSTERED ([JobCollectionScoreID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobCollectionScore_JobCollection] FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_JobCollectionID]
    ON [dbo].[JobCollectionScore]([JobCollectionID] ASC) WITH (FILLFACTOR = 90);


GO

