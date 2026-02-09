CREATE TYPE [dbo].[CandidateRepliedWithType] AS TABLE (
    [CandidateID]           INT            NOT NULL,
    [SurveyQuestionID]      INT            NOT NULL,
    [SurveyOfferedAnswerID] INT            NULL,
    [RepliedWithOtherText]  VARCHAR (1000) NULL,
    [UserID]                INT            NOT NULL,
    [ISSurveyType]          INT            NOT NULL);


GO

