CREATE TABLE [dbo].[SurveySelectionTxn] (
    [SurveySelectionTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionID]          INT              NOT NULL,
    [SurveyResponseId]     INT              NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SurveySelectionTxnID] ASC) WITH (FILLFACTOR = 85)
);


GO

CREATE NONCLUSTERED INDEX [Ix_SelectionID]
    ON [dbo].[SurveySelectionTxn]([SelectionID] ASC) WITH (FILLFACTOR = 85);


GO

