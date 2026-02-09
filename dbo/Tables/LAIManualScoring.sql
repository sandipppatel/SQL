CREATE TABLE [dbo].[LAIManualScoring] (
    [CityID]             INT              NULL,
    [StateID]            INT              NULL,
    [ManualScoring]      INT              NOT NULL,
    [CountryID]          INT              CONSTRAINT [DF_LAIManualScoring_CountryID] DEFAULT ((1)) NULL,
    [OverrideScore]      BIT              CONSTRAINT [DF_LAIManualScoring_OverrideScore] DEFAULT ((0)) NOT NULL,
    [LAIManualScoringID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [ScoreDate]          DATETIME         CONSTRAINT [DF_LAIManualScoring_ScoreDate] DEFAULT (getdate()) NULL,
    [ScoreBy]            INT              CONSTRAINT [DF_LAIManualScoring_ScoreBy] DEFAULT ((1)) NULL,
    PRIMARY KEY CLUSTERED ([LAIManualScoringID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CityID]
    ON [dbo].[LAIManualScoring]([CityID] ASC)
    INCLUDE([ManualScoring], [OverrideScore]) WITH (FILLFACTOR = 90);


GO

