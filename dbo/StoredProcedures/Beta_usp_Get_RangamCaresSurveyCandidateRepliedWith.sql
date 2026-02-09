


CREATE PROCEDURE [Beta_usp_Get_RangamCaresSurveyCandidateRepliedWith]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 17-9-2019
-- Description	: Get the Details for Candidate who has filled Rangam Surevy BY CandidateID and CaseMasterID,ActionID
-- Parameters	: Exec [Beta_usp_Get_RangamCaresSurveyCandidateRepliedWith] 1214488,13,29,1

					
-- =============================================
 @CandidateID int =0 ,
 @ActionID int = 0,
 @CaseMasteID INT=0,
 @CompanyID tinyint = 1
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF(@CaseMasteID IS NOT NULL OR @CaseMasteID >0 )
		BEGIN
			SELECT CRW.CandidateRepliedWithID,
			CRW.CaseMasterID,QuestionText, 
			ISNULL(SOA.OfferedAnswerText,
			CRW.RepliedWithOtherText)
			--Count(1) Over() as TotalCount
			FROM CandidateRepliedWith CRW WITH (NOLOCK)
			LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON SQ.SurveyQuestionID=CRW.SurveyQuestionID
			LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON SQA.SurveyQuestionID=CRW.SurveyQuestionID
			LEFT JOIN SurveyOfferedAnswer SOA  WITH (NOLOCK) ON SOA.SurveyOfferedAnswerID=CRW.SurveyOfferedAnswerID
			WHERE SQA.ActionID=@ActionID AND CRW.CandidateID=@CandidateID  AND CRW.CaseMasterID=@CaseMasteID AND CRW.CompanyID=@CompanyID
		END

	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

