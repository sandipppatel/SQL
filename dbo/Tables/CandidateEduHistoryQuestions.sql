CREATE TABLE [dbo].[CandidateEduHistoryQuestions] (
    [CandidateEduHistoryQuestionsID] INT              IDENTITY (1, 1) NOT NULL,
    [EducationHistoryQuestionsID]    INT              NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [Answer]                         VARCHAR (255)    NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateEduHistoryQuestions] PRIMARY KEY CLUSTERED ([CandidateEduHistoryQuestionsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateEduHistoryQuestions_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

