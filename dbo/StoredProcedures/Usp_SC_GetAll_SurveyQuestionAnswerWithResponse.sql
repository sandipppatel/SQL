
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 15-03-2024
-- Description:	Get Survey Question & Answers Data
-- EXEC Usp_SC_GetAll_SurveyQuestionAnswerWithResponse 41,52,NULL,1,14342,2
-- =============================================
CREATE PROCEDURE[Usp_SC_GetAll_SurveyQuestionAnswerWithResponse] @SurveyTypeMasterId AS INT = NULL,
@SurveyMasterId AS INT = NULL,
@SurveySectionMasterId AS INT = NULL,
@IsOnlyActive AS BIT = 1,
@MemberId AS INT = NULL,
@SurveyMemberTypeID AS INT = NULL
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
		   ,ssm.SurveySectionMasterId
		   ,srt.SurveyAnswerMasterId AS ResponseSurveyAnswerMasterId
		   ,srt.OtherResponse AS ResponseOtherResponse
		FROM SurveyQuestionMaster sqm WITH (NOLOCK)
		INNER JOIN SurveyInputTypes sit WITH (NOLOCK)
			ON sqm.SurveyInputTypeId = sit.SurveyInputTypeID
		INNER JOIN SurveySectionMaster ssm WITH (NOLOCK)
			ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
		INNER JOIN SurveyMaster sm WITH (NOLOCK)
			ON ssm.SurveyMasterId = sm.SurveyMasterId
		INNER JOIN SurveyTypeMaster stm WITH (NOLOCK)
			ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
		LEFT JOIN SurveyResponse sr WITH (NOLOCK)
			ON sr.MemberId = @MemberId
				AND sr.SurveyMemberTypeID = @SurveyMemberTypeID
				AND sr.SurveyMasterID = @SurveyMasterId
		LEFT JOIN SurveyResponseTxn srt WITH (NOLOCK)
			ON srt.SurveyResponseId = sr.SurveyResponseId
				AND srt.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId
		WHERE (stm.SurveyTypeMasterId = @SurveyTypeMasterId
		OR (@SurveyTypeMasterId IS NULL
		AND (1 = 1)))
		AND (sm.SurveyMasterId = @SurveyMasterId
		OR (@SurveyMasterId IS NULL
		AND (1 = 1)))
		AND (ssm.SurveySectionMasterId = @SurveySectionMasterId
		OR (@SurveySectionMasterId IS NULL
		AND (1 = 1)))
		AND (sqm.IsActive = @IsOnlyActive
		OR (@IsOnlyActive = 0
		AND (1 = 1)));

		SELECT
			sam.SurveyAnswerMasterId
		   ,sam.SurveyQuestionMasterId
		   ,sam.AnswerText
		   ,ISNULL(sam.Legend, '') AS Legend
		   ,sam.IsAdditionalInput
		   ,sam.IsActive
		FROM SurveyAnswerMaster sam WITH (NOLOCK)
		INNER JOIN SurveyQuestionMaster sqm WITH (NOLOCK)
			ON sam.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId
		INNER JOIN SurveySectionMaster ssm WITH (NOLOCK)
			ON sqm.SurveySectionMasterId = ssm.SurveySectionMasterId
		INNER JOIN SurveyMaster sm WITH (NOLOCK)
			ON ssm.SurveyMasterId = sm.SurveyMasterId
		INNER JOIN SurveyTypeMaster stm WITH (NOLOCK)
			ON sm.SurveyTypeMasterId = stm.SurveyTypeMasterId
		WHERE (stm.SurveyTypeMasterId = @SurveyTypeMasterId
		OR (@SurveyTypeMasterId IS NULL
		AND (1 = 1)))
		AND (sm.SurveyMasterId = @SurveyMasterId
		OR (@SurveyMasterId IS NULL
		AND (1 = 1)))
		AND (ssm.SurveySectionMasterId = @SurveySectionMasterId
		OR (@SurveySectionMasterId IS NULL
		AND (1 = 1)))
		AND (sqm.IsActive = @IsOnlyActive
		OR (@IsOnlyActive = 0
		AND (1 = 1)));
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

