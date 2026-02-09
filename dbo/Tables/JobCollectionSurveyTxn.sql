CREATE TABLE [dbo].[JobCollectionSurveyTxn] (
    [JobCollectionSurveyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [JobCollectionID]          INT              NOT NULL,
    [SurveyResponseID]         INT              NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([JobCollectionSurveyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_JobCollection_JobCollectionSurveyTxn] FOREIGN KEY ([JobCollectionID]) REFERENCES [dbo].[JobCollection] ([JobCollectionID]),
    CONSTRAINT [FK_SurveyResponse_JobCollectionSurveyTxn] FOREIGN KEY ([SurveyResponseID]) REFERENCES [dbo].[SurveyResponse] ([SurveyResponseId])
);


GO

