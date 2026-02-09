CREATE TABLE [dbo].[SurveyResponseTxn] (
    [SurveyResponseTxnId]    INT              IDENTITY (1, 1) NOT NULL,
    [SurveyResponseId]       INT              NOT NULL,
    [SurveyQuestionMasterId] INT              NOT NULL,
    [SurveyAnswerMasterId]   INT              NULL,
    [OtherResponse]          NVARCHAR (2048)  NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyResponseTxn] PRIMARY KEY CLUSTERED ([SurveyResponseTxnId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyResponseTxn_SurveyQuestionMaster] FOREIGN KEY ([SurveyQuestionMasterId]) REFERENCES [dbo].[SurveyQuestionMaster] ([SurveyQuestionMasterId]),
    CONSTRAINT [FK_SurveyResponseTxn_SurveyResponse] FOREIGN KEY ([SurveyResponseId]) REFERENCES [dbo].[SurveyResponse] ([SurveyResponseId])
);


GO

CREATE NONCLUSTERED INDEX [IX_SurveyResponseTxn_SurveyResponseId]
    ON [dbo].[SurveyResponseTxn]([SurveyResponseId] ASC)
    INCLUDE([SurveyQuestionMasterId], [SurveyAnswerMasterId]) WITH (FILLFACTOR = 85);


GO

