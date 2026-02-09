CREATE TYPE [dbo].[TT_SC_SurveyAnswerInsertType] AS TABLE (
    [SurveyQuestionMasterId] INT            NULL,
    [CompanyId]              INT            NULL,
    [AnswerText]             NVARCHAR (MAX) NULL,
    [Legend]                 NVARCHAR (10)  NULL,
    [IsAdditionalInput]      BIT            NULL,
    [IsActive]               BIT            NULL,
    [CreatedBy]              INT            NULL,
    [CreatedDate]            DATETIME       NULL);


GO

