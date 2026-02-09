

CREATE PROCEDURE [Usp_SC_GetAll_SurveyResponse]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 16-12-2021
-- EXEC Usp_SC_GetAll_SurveyResponse 3,1,4
-- =============================================
@SurveyMemberTypeID AS INT = 0,
@MemberID AS INT = 0,
@SurveyMasterID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			sr.SurveyResponseId
			,sr.MemberId
			,sr.SurveyMemberTypeID
			,sr.SurveyMasterID
			,sr.StartDateUtc
			,sr.EndDateUtc
			,sr.EventMasterId
			,srt.SurveyResponseTxnId
			,srt.SurveyQuestionMasterId
			,srt.SurveyAnswerMasterId
			,srt.OtherResponse
			,sqm.QuestionText
			,sam.AnswerText
		FROM 
			SurveyResponse sr WITH(NOLOCK)
			INNER JOIN SurveyResponseTxn srt WITH(NOLOCK)
			ON sr.SurveyResponseId = srt.SurveyResponseId
			INNER JOIN SurveyQuestionMaster sqm WITH(NOLOCK)
			ON srt.SurveyQuestionMasterId = sqm.SurveyQuestionMasterId
			INNER JOIN SurveyAnswerMaster sam WITH(NOLOCK)
			ON srt.SurveyAnswerMasterId = sam.SurveyAnswerMasterId
		WHERE sr.SurveyMemberTypeID = @SurveyMemberTypeID AND sr.MemberID = @MemberID
		AND sr.SurveyMasterID = @SurveyMasterID
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

