

CREATE PROCEDURE[Usp_SC_GetAll_SurveyQuestionAnswerForDisplay]
-- =============================================================================
-- Author:		 vishakha Thrave
-- Create date:  12-22-2021
-- Description:	 Get Survey Question & Answers with Answer options
-- EXEC command: Usp_SC_GetAll_SurveyQuestionAnswerForDisplay 5 , 6, NULL, 210
-- ==============================================================================
@SurveyTypeMasterId AS INT = NULL,
@SurveyMasterId AS INT = NULL,
@SurveySectionMasterId AS INT = NULL,
@ResponseId AS INT = NULL,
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
			,IsNULL(srt.SurveyAnswerMasterId, 0) As SurveyAnswerMasterIdList
		FROM SurveyQuestionMaster sqm WITH(NOLOCK)
				INNER JOIN SurveyInputTypes sit WITH (NOLOCK)
			ON sqm.SurveyInputTypeId = sit.SurveyInputTypeID
				INNER JOIN SurveySectionMaster ssm WITH(NOLOCK)
			ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
				INNER JOIN SurveyMaster sm WITH(NOLOCK)
			ON ssm.SurveyMasterId = sm.SurveyMasterId
				INNER JOIN SurveyTypeMaster stm WITH(NOLOCK)
			ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
		OUTER APPLY
			(SELECT STUFF((SELECT ', ' + CAST(s.SurveyAnswerMasterId AS VARCHAR(10)) [text()]
         FROM SurveyResponseTxn s
         WHERE SurveyQuestionMasterId = t.SurveyQuestionMasterId and SurveyResponseId = @ResponseId
         FOR XML PATH(''), TYPE)
        .value('.','NVARCHAR(MAX)'),1,2,' ') surveyanswermasterid
         FROM SurveyResponseTxn t(NOLOCK)
         WHERE SurveyResponseId = @ResponseId  AND SurveyQuestionMasterId = sqm.SurveyQuestionMasterId group by t.SurveyQuestionMasterId
			
			--SELECT  *
			--FROM SurveyResponseTxn (NOLOCK)
			--WHERE SurveyResponseId = @ResponseId AND SurveyQuestionMasterId = sqm.SurveyQuestionMasterId
			) AS srt
		 WHERE (stm.SurveyTypeMasterId = @SurveyTypeMasterId OR (@SurveyTypeMasterId IS NULL AND (1 = 1)))
			 AND (sm.SurveyMasterId = @SurveyMasterId OR (@SurveyMasterId IS NULL AND (1 = 1)))
			 AND (ssm.SurveySectionMasterId = @SurveySectionMasterId OR (@SurveySectionMasterId IS NULL AND (1 = 1)))
			 AND (sqm.IsActive = @IsOnlyActive OR (@IsOnlyActive = 0 AND (1 = 1)))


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

