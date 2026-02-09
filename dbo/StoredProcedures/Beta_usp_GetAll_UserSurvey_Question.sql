


CREATE PROCEDURE [Beta_usp_GetAll_UserSurvey_Question]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 07/05/2019
-- Description	: Get All SP User Survey Question with Answers.
--Parameters	: Exec [Beta_usp_GetAll_UserSurvey_Question] 1,0,1
-- =============================================
@PageNo INT = NULL
,@PageSize INT = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;	
		
		
			
		SELECT SurveyQuestionID=UserSurveyQuestionID 
			,QuestionText=UserQuestionText 			
		 FROM UserSurveyQuestion WITH(NOLOCK)
			WHERE CompanyID=@CompanyID
                         
		SELECT  SurveyInputTypeName=SIT.SurveyInputTypeName,
				SurveyQuestionID=USQ.UserSurveyQuestionID, 
				QuestionText=USQ.UserQuestionText, 
                SurveyOfferedAnswerID=USOA.UserSurveyOfferedAnswerID,  
				OfferedAnswerText=USOA.UserOfferedAnswerText
		FROM   UserSurveyQuestion USQ  WITH(NOLOCK)
		LEFT JOIN UserSurveyOfferedAnswer USOA WITH(NOLOCK)
			ON USQ.UserSurveyQuestionID = USOA.UserSurveyQuestionID 
		INNER JOIN SurveyInputTypes SIT WITH(NOLOCK)
			ON USQ.SurveyInputTypeID = SIT.SurveyInputTypeID					

		WHERE USOA.UserSurveyOfferedAnswerID IS NOT NULL
			AND USQ.CompanyID=@CompanyID
		ORDER BY USQ.UserSurveyQuestionID,
			USOA.UserSurveyOfferedAnswerID  ASC	

		SELECT ReviewPeriodID
			,ReviewPeriodText
			,StartDate
			,EndDate
			,ReviewStartFrom
			,ReviewEndTo 
		FROM SurveyReviewPeriod WITH(NOLOCK)
		WHERE CAST(GETDATE() AS DATE) 
			BETWEEN CAST(StartDate AS DATE) AND CAST(EndDate AS DATE)


		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

