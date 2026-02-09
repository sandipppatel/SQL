


 CREATE PROCEDURE [Beta_usp_Get_RangamCaresSurveyCandidateRepliedWith_V2]
-- =============================================
-- Author		: Ravisha Joshi
-- Create date	: 17-Jan-2024
-- Description	: Get the Details for Candidate who has filled Rangam Surevy BY CandidateID and CaseMasterID
-- Parameters	: Exec [Beta_usp_Get_RangamCaresSurveyCandidateRepliedWith_V2] 1193867,54,1

					
-- =============================================
 @CandidateID int =0 ,
 @CaseMasterID INT=0,
 @CompanyID tinyint = 1,
 @SelectionID int = 0,
 @SurveyMasterID int = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@CaseMasterID IS NOT NULL AND @CaseMasterID >0 )
		BEGIN
			SELECT sr.SurveyResponseId,
			CSCMT.CaseMasterID,
			QuestionText, 
			ISNULL(SAM.AnswerText,
			srt.OtherResponse) AS AnswerText
			--Count(1) Over() as TotalCount
			FROM SurveyResponse sr WITH (NOLOCK)
			inner join SurveyResponseTxn srt with(nolock) on srt.SurveyResponseId = sr.SurveyResponseId
			LEFT JOIN SurveyQuestionmaster SQ WITH (NOLOCK) ON SQ.SurveyQuestionMasterId = srt.SurveyQuestionMasterID
			LEFT JOIN CandidateSurveyTxn cst WITH(NOLOCK) ON cst.SurveyResponseId = srt.SurveyResponseId
			LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK) ON CSCMT.CandidateSurveyTxnID = cst.CandidateSurveyTxnID
			LEFT JOIN SurveyAnswerMaster SAM  WITH (NOLOCK) ON SAM.SurveyAnswerMasterID = srt.SurveyAnswerMasterID
			WHERE cst.CandidateID = @CandidateID AND sq.CompanyID = @CompanyID AND CSCMT.CaseMasterID = @CaseMasterID 
				AND sr.SurveyMasterID = @SurveyMasterID
		END

		ELSE IF(@SelectionID IS NOT NULL AND @SelectionID >0 )
		BEGIN
			SELECT sr.SurveyResponseId,
			CSCMT.CaseMasterID,
			QuestionText, 
			ISNULL(SAM.AnswerText,
			srt.OtherResponse) AS AnswerText
			--Count(1) Over() as TotalCount
			FROM SurveyResponse sr WITH (NOLOCK)
			inner join SurveyResponseTxn srt with(nolock) on srt.SurveyResponseId = sr.SurveyResponseId
			INNER JOIN SurveySelectionTxn  sst WITH(NOLOCK) ON sst.SurveyResponseId = sr.SurveyResponseId
			LEFT JOIN SurveyQuestionmaster SQ WITH (NOLOCK) ON SQ.SurveyQuestionMasterId = srt.SurveyQuestionMasterID
			LEFT JOIN CandidateSurveyTxn cst WITH(NOLOCK) ON cst.SurveyResponseId = srt.SurveyResponseId
			LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH(NOLOCK) ON CSCMT.CandidateSurveyTxnID = cst.CandidateSurveyTxnID
			LEFT JOIN SurveyAnswerMaster SAM  WITH (NOLOCK) ON SAM.SurveyAnswerMasterID = srt.SurveyAnswerMasterID
			WHERE cst.CandidateID = @CandidateID AND sq.CompanyID = @CompanyID AND sst.SelectionID = @SelectionID	
				AND sr.SurveyMasterID = @SurveyMasterID
		END
		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

