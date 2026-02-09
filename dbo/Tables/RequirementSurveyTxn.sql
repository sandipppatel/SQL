CREATE TABLE [dbo].[RequirementSurveyTxn] (
    [RequirementSurveyTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]          INT              NOT NULL,
    [SurveyResponseId]       INT              NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([RequirementSurveyTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementMaster_RequirementSurveyTxn] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_SurveyResponse_RequirementSurveyTxn] FOREIGN KEY ([SurveyResponseId]) REFERENCES [dbo].[SurveyResponse] ([SurveyResponseId])
);


GO

