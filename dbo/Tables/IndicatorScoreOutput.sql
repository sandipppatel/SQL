CREATE TABLE [dbo].[IndicatorScoreOutput] (
    [IndicatorScoreOutputID]   INT              IDENTITY (1, 1) NOT NULL,
    [IndicatorScoreInstanceID] INT              NULL,
    [JAIScore]                 DECIMAL (9, 2)   NULL,
    [LAIScore]                 DECIMAL (9, 2)   NULL,
    [EAIScore]                 DECIMAL (9, 2)   NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CheckScoreOutput] PRIMARY KEY CLUSTERED ([IndicatorScoreOutputID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_IndicatorScoreOutput_IndicatorScoreInstance] FOREIGN KEY ([IndicatorScoreInstanceID]) REFERENCES [dbo].[IndicatorScoreInstance] ([IndicatorScoreInstanceID])
);


GO

