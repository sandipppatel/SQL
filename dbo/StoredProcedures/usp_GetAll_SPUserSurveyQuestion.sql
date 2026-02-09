

CREATE PROCEDURE [usp_GetAll_SPUserSurveyQuestion]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 31-03-2017
	-- Description	: Get All SP User Survey Question with Answers.
	--Parameters	: Exec [usp_GetAll_SPUserSurveyQuestion] 3 
	-- =============================================
	@PageNo int = NULL,
	@PageSize int = Null
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		

		 SELECT       UserSurveyQuestionID as SPSurveyQuestionID,UserQuestionText AS SPQuestionText

		 FROM            UserSurveyQuestion 
                         
		


		SELECT         dbo.SurveyInputTypes.SurveyInputTypeName AS SPSurveyInputTypeName,
						dbo.UserSurveyQuestion.UserSurveyQuestionID AS SPSurveyQuestionID, 
						dbo.UserSurveyQuestion.UserQuestionText AS SPQuestionText, 
                       dbo.UserSurveyOfferedAnswer.UserSurveyOfferedAnswerID AS SPSurveyOfferedAnswerID,  
					   dbo.UserSurveyOfferedAnswer.UserOfferedAnswerText AS SPOfferedAnswerText
		FROM             dbo.UserSurveyQuestion Left JOIN
                         dbo.UserSurveyOfferedAnswer ON dbo.UserSurveyQuestion.UserSurveyQuestionID = dbo.UserSurveyOfferedAnswer.UserSurveyQuestionID INNER JOIN                         
                         dbo.SurveyInputTypes ON dbo.UserSurveyQuestion.SurveyInputTypeID = dbo.SurveyInputTypes.SurveyInputTypeID					

		Where			dbo.UserSurveyOfferedAnswer.UserSurveyOfferedAnswerID IS NOT NULL
		
		order by dbo.UserSurveyQuestion.UserSurveyQuestionID,dbo.UserSurveyOfferedAnswer.UserSurveyOfferedAnswerID  asc	

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

