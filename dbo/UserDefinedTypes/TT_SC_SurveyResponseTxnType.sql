CREATE TYPE [dbo].[TT_SC_SurveyResponseTxnType] AS TABLE (
    [SurveyQuestionMasterId] INT             NOT NULL,
    [SurveyAnswerMasterId]   INT             NOT NULL,
    [OtherResponse]          NVARCHAR (2048) NULL);


GO

