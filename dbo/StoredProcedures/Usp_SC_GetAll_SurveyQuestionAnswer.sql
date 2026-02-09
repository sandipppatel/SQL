
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 25-11-2021
-- Description:	Get Survey Question & Answers Data
-- EXEC Usp_SC_GetAll_SurveyQuestionAnswer 1, NULL, NULL, 1
-- =============================================
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_SurveyQuestionAnswer]
@SurveyTypeMasterId AS INT = NULL,
@SurveyMasterId AS INT = NULL,
@SurveySectionMasterId AS INT = NULL,
@IsOnlyActive AS BIT = 1
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			sqm.SurveyQuestionMasterId
		   ,sqm.SortOrder
		   ,sqm.QuestionText
		   ,sqm.SurveyInputTypeId
		   ,sqm.IsActive
		   ,sit.SurveyInputTypeName
		   ,sqm.IsRequired
		   ,stm.SurveyTypeMasterId	
		   ,ssm.SectionName   	    
		FROM SurveyQuestionMaster sqm WITH(NOLOCK)
		 INNER JOIN SurveyInputTypes sit WITH (NOLOCK)
			ON sqm.SurveyInputTypeId = sit.SurveyInputTypeID
		 INNER JOIN SurveySectionMaster ssm WITH(NOLOCK)
			ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
		 INNER JOIN SurveyMaster sm WITH(NOLOCK)
			ON ssm.SurveyMasterId = sm.SurveyMasterId
		 INNER JOIN SurveyTypeMaster stm WITH(NOLOCK)
			ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
		 WHERE (stm.SurveyTypeMasterId = @SurveyTypeMasterId OR (@SurveyTypeMasterId IS NULL AND (1 = 1)))
		 AND (sm.SurveyMasterId = @SurveyMasterId OR (@SurveyMasterId IS NULL AND (1 = 1)))
		 AND (ssm.SurveySectionMasterId = @SurveySectionMasterId OR (@SurveySectionMasterId IS NULL AND (1 = 1)))
		 AND (sqm.IsActive = @IsOnlyActive OR (@IsOnlyActive = 0 AND (1 = 1)))
		 AND EXISTS(select 1 from SurveyAnswerMaster SAM WHERE SAM.SurveyQuestionMasterId=sqm.SurveyQuestionMasterId)

		 SELECT 
			sam.SurveyAnswerMasterId
		   ,sam.SurveyQuestionMasterId
		   ,sam.AnswerText
		   ,ISNULL(sam.Legend, '') AS Legend
		   ,sam.IsAdditionalInput
		   ,sam.IsActive 
		FROM SurveyAnswerMaster  sam WITH(NOLOCK)
		 INNER JOIN SurveyQuestionMaster sqm WITH (NOLOCK)
			ON sam.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId
		 INNER JOIN SurveySectionMaster ssm WITH(NOLOCK)
			ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
		 INNER JOIN SurveyMaster sm WITH(NOLOCK)
			ON ssm.SurveyMasterId = sm.SurveyMasterId
		 INNER JOIN SurveyTypeMaster stm WITH(NOLOCK)
			ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
		 WHERE (stm.SurveyTypeMasterId = @SurveyTypeMasterId OR (@SurveyTypeMasterId IS NULL AND (1 = 1)))
		 AND (sm.SurveyMasterId = @SurveyMasterId OR (@SurveyMasterId IS NULL AND (1 = 1)))
		 AND (ssm.SurveySectionMasterId = @SurveySectionMasterId OR (@SurveySectionMasterId IS NULL AND (1 = 1)))
		 AND (sqm.IsActive = @IsOnlyActive OR (@IsOnlyActive = 0 AND (1 = 1)))

	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

