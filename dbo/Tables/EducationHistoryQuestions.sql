CREATE TABLE [dbo].[EducationHistoryQuestions] (
    [EducationHistoryQuestionsID]   INT              IDENTITY (1, 1) NOT NULL,
    [EducationHistoryQuestionsText] VARCHAR (500)    NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EducationHistoryQuestions] PRIMARY KEY CLUSTERED ([EducationHistoryQuestionsID] ASC) WITH (FILLFACTOR = 90)
);


GO

