CREATE TYPE [dbo].[TT_SC_SurveyAnswerUpdateType] AS TABLE (
    [SurveyAnswerMasterId] INT            NOT NULL,
    [AnswerText]           NVARCHAR (MAX) NULL,
    [Legend]               NVARCHAR (10)  NULL,
    [IsAdditionalInput]    BIT            NULL,
    [ModifyBy]             INT            NULL,
    [ModifyDate]           DATETIME       NULL);


GO

