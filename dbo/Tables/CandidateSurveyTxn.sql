CREATE TABLE [dbo].[CandidateSurveyTxn] (
    [CandidateSurveyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]          INT              NOT NULL,
    [SurveyResponseId]     INT              NOT NULL,
    [EAI]                  DECIMAL (5)      NULL,
    [ScoreDate]            DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSurveyTxnID] ASC) WITH (FILLFACTOR = 85),
    CONSTRAINT [FK_CandidateMaster_CandidateSurveyTxn] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_SurveyResponse_CandidateSurveyTxn] FOREIGN KEY ([SurveyResponseId]) REFERENCES [dbo].[SurveyResponse] ([SurveyResponseId])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateSurveyTxn_SurveyResponseId]
    ON [dbo].[CandidateSurveyTxn]([SurveyResponseId] ASC) WITH (FILLFACTOR = 85);


GO

