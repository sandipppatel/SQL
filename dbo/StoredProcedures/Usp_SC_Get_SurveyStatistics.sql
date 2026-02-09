
CREATE PROCEDURE [Usp_SC_Get_SurveyStatistics]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 16-03-2024
-- Description:	Get survey response statistics
-- EXEC Usp_SC_Get_SurveyStatistics 2, 52, 14342
-- =============================================
@SurveyMemberTypeID AS INT = 0,
@SurveyMasterId AS INT = 0,
@MemberId AS INT = 0 
AS
BEGIN 
	DECLARE @TotalQuestions AS INT = 0;
	DECLARE @AnsweredQuestions AS INT = 0;
	DECLARE @SurveyResponseId AS INT = 0;

	SET @SurveyResponseId = (SELECT TOP 1
			sr.SurveyResponseId
		FROM SurveyResponse sr WITH (NOLOCK)
		WHERE sr.SurveyMemberTypeID = @SurveyMemberTypeID
		AND sr.MemberId = @MemberId
		AND sr.SurveyMasterID = @SurveyMasterId);

	SET @AnsweredQuestions = (SELECT
			COUNT(srt.SurveyResponseTxnId)
		FROM SurveyResponseTxn srt WITH (NOLOCK)
		WHERE srt.SurveyResponseId = @SurveyResponseId);

	SET @TotalQuestions = (SELECT
			COUNT(SurveyQuestionMasterId)
		FROM SurveyQuestionMaster WITH (NOLOCK)
		WHERE SurveySectionMasterId IN (SELECT
				SurveySectionMasterId
			FROM SurveySectionMaster WITH (NOLOCK)
			WHERE SurveyMasterID = @SurveyMasterId
			AND IsActive = 1));

	SELECT
		@SurveyResponseId AS SurveyResponseId
	   ,@TotalQuestions AS TotalQuestions
	   ,@AnsweredQuestions AS AnsweredQuestions;
END

GO

