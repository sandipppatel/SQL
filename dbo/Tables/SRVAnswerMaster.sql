CREATE TABLE [dbo].[SRVAnswerMaster] (
    [SurveyAnswerMasterId]   INT              IDENTITY (1, 1) NOT NULL,
    [SurveyQuestionMasterId] INT              NOT NULL,
    [CompanyId]              INT              NOT NULL,
    [AnswerText]             NVARCHAR (2048)  NOT NULL,
    [Legend]                 NVARCHAR (10)    NULL,
    [IsAdditionalInput]      BIT              NOT NULL,
    [IsActive]               BIT              NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         NOT NULL,
    [ModifyBy]               INT              NULL,
    [ModifyDate]             DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL
);


GO

