


-- =============================================
-- Author:		Ravisha
-- Create date: 08-Feb-2024
-- Description:	Get All Training Survey Qn - Ans
-- =============================================
CREATE PROCEDURE [Usp_SC_GetAll_SurveyTxn]
@SurveySectionMasterId AS INT = 0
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
			,STM.[TenantMasterId]
			,SM.SurveyTypeMasterId
			,SM.SurveyMasterId	
			,TotalCount = Count(1)	OVER()
		FROM SurveyQuestionMaster SQM WITH (NOLOCK)
		INNER JOIN SurveyInputTypes SIT WITH (NOLOCK) ON SQM.SurveyInputTypeId = SIT.SurveyInputTypeID
		INNER JOIN SurveySectionMaster SSM WITH(NOLOCK) ON SSM.SurveySectionMasterId = SQM.SurveySectionMasterId
		INNER JOIN SurveyMaster SM WITH(NOLOCK) ON SM.SurveyMasterId = SSM.SurveyMasterId
		INNER JOIN SurveyTypeMaster STM WITH(NOLOCK) ON STM.SurveyTypeMasterId = SM.SurveyTypeMasterId				
		WHERE SQM.SurveySectionMasterId = @SurveySectionMasterId 
	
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
		

		--SELECT
		--	STM.[TenantMasterId]
		--	,STM.[SurveyTypeMasterId]
		--	,SM.[SurveyMasterId]
		--	,SSM.SurveySectionMasterId
			
		--FROM SurveyTypeMaster STM WITH(NOLOCK)
		--INNER JOIN SurveyMaster SM WITH(NOLOCK) ON STM.SurveyTypeMasterId = SM.SurveyTypeMasterId
		--INNER JOIN SurveySectionMaster SSM WITH(NOLOCK) ON SSM.SurveyMasterID = SM.SurveyMasterID
		--WHERE SurveySectionMasterId = @SurveySectionMasterId

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

