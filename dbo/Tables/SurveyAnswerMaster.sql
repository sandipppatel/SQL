CREATE TABLE [dbo].[SurveyAnswerMaster] (
    [SurveyAnswerMasterId]   INT              IDENTITY (1, 1) NOT NULL,
    [SurveyQuestionMasterId] INT              NOT NULL,
    [CompanyId]              INT              NOT NULL,
    [AnswerText]             NVARCHAR (2048)  NOT NULL,
    [Legend]                 NVARCHAR (10)    NULL,
    [IsAdditionalInput]      BIT              NOT NULL,
    [IsActive]               BIT              NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_SurveyAnswerMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifyBy]               INT              NULL,
    [ModifyDate]             DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyAnswerMaster] PRIMARY KEY CLUSTERED ([SurveyAnswerMasterId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SurveyAnswerMaster_SurveyQuestionMaster] FOREIGN KEY ([SurveyQuestionMasterId]) REFERENCES [dbo].[SurveyQuestionMaster] ([SurveyQuestionMasterId])
);


GO

