
-- =============================================
-- Author:		Aravindhan. R
-- Create date: 11-10-2021
-- Description:	Get All Training Survey Qn - Ans
-- =============================================
CREATE PROCEDURE [Usp_SC_Get_SurveyQnTxn]
@SurveyQuestionMasterId AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT
			SQM.[SurveyQuestionMasterId]
			,SQM.[SurveySectionMasterId]
			,SQM.[CompanyId]
			,SQM.[SortOrder]
			,SQM.[QuestionText]
			,SQM.[SurveyInputTypeId]
			,SQM.[IsRequired]
			,SQM.[IsActive]
			,SQM.[CreatedBy]
			,SQM.[CreatedDate]
			,SQM.[ModifyBy]
			,SQM.[ModifyDate]
			,SIT.SurveyInputTypeID
			,SIT.SurveyInputTypeName		  
		FROM SurveyQuestionMaster SQM WITH (NOLOCK)
		INNER JOIN SurveyInputTypes SIT WITH (NOLOCK)
			ON SQM.SurveyInputTypeId = SIT.SurveyInputTypeID
		WHERE SQM.SurveyQuestionMasterId = @SurveyQuestionMasterId 
	
		SELECT
			[SurveyAnswerMasterId]
			,SAM.[SurveyQuestionMasterId]
			,SAM.[CompanyId]
			,SAM.[AnswerText]
			,SAM.[Legend]
			,SAM.[IsAdditionalInput]
			,SAM.[IsActive]
			,SAM.[CreatedBy]
			,SAM.[CreatedDate]
			,SAM.[ModifyBy]
			,SAM.[ModifyDate]
		FROM SurveyAnswerMaster SAM WITH (NOLOCK)
		INNER JOIN SurveyQuestionMaster SQM WITH (NOLOCK)
			ON SAM.[SurveyQuestionMasterId] = SQM.[SurveyQuestionMasterId]		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

