

CREATE PROCEDURE [usp_GetAll_SurveyQuestionWithAnswers]
	-- =============================================
	-- Author		: Sandip Patel
	-- Create date	: 17-01-2017
	-- Description	: Get All Survey Question with Answers.
	--Parameters	: Exec [usp_GetAll_SurveyQuestionWithAnswers] 3 
	-- =============================================
	@ActionId int = NULL,
	@SelectionID int = Null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@ActionId IS NULL)
			BEGIN
				SELECT @ActionId = 3
			END

		 SELECT        SurveyQuestion.SurveyQuestionID, SurveyQuestion.QuestionText, SurveyQuestionAction.ActionID, SurveyQuestion.SurveyInputTypeID
		 FROM            SurveyQuestion INNER JOIN
                         SurveyQuestionAction ON SurveyQuestion.SurveyQuestionID = SurveyQuestionAction.SurveyQuestionID
		 WHERE dbo.SurveyQuestionAction.ActionID = @ActionId


		SELECT         dbo.SurveyInputTypes.SurveyInputTypeName, dbo.SurveyQuestion.SurveyQuestionID, dbo.SurveyQuestion.QuestionText, 
                       dbo.SurveyOfferedAnswer.SurveyOfferedAnswerID,  dbo.SurveyOfferedAnswer.OfferedAnswerText, dbo.SurveyQuestionAction.ActionID
		FROM             dbo.SurveyQuestion Left JOIN
                         dbo.SurveyOfferedAnswer ON dbo.SurveyQuestion.SurveyQuestionID = dbo.SurveyOfferedAnswer.SurveyQuestionID INNER JOIN
                         dbo.SurveyQuestionAction ON dbo.SurveyQuestion.SurveyQuestionID = dbo.SurveyQuestionAction.SurveyQuestionID INNER JOIN
                         dbo.SurveyInputTypes ON dbo.SurveyQuestion.SurveyInputTypeID = dbo.SurveyInputTypes.SurveyInputTypeID					
		WHERE dbo.SurveyQuestionAction.ActionID = @ActionId
		order by dbo.SurveyQuestion.SurveyQuestionID asc
				 
		 
		 Select CandidateID from Selection Where SelectionID = @SelectionID
			



		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

