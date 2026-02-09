CREATE TYPE [dbo].[UserRepliedWithType] AS TABLE (
    [UserID]                    INT NOT NULL,
    [UserSurveyQuestionID]      INT NOT NULL,
    [UserSurveyOfferedAnswerID] INT NULL,
    [ReviewPeriodID]            INT NULL);


GO

