CREATE PROCEDURE [Beta_usp_GetAll_ExitInterview_ActionWise]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 27/10/2023
	-- Description	: Get All Exit Interview info
	--Parameters	: Exec [Beta_usp_GetAll_ExitInterview_ActionWise] 1250959, 16,1
-- =============================================
@CandidateID INT=0
,@ActionID INT=0
,@CompanyID TINYINT=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN 
				SET @CompanyID=1
			END
		IF @ActionID IS NULL OR @ActionID=0
			BEGIN
				SET @ActionID=16 
			END

		SELECT 
			SQ.CompanyID			
			,SQ.SurveyQuestionID
			,SQ.QuestionText
			,SOA.SurveyOfferedAnswerID
			,ISNULL(SOA.OfferedAnswerText,CRW.RepliedWithOtherText) as OfferedAnswerText
			,ISNULL(SOA.OfferedAnswerText,CRW.RepliedWithOtherText) as RepliedWithOtherText
			,SurveyActionID=SQA.ActionID
			,SIT.SurveyInputTypeName

		FROM dbo.SurveyQuestion SQ WITH(NOLOCK) 
		LEFT JOIN dbo.SurveyOfferedAnswer SOA WITH(NOLOCK)  
			ON SOA.SurveyQuestionID = SQ.SurveyQuestionID 
		INNER JOIN dbo.SurveyQuestionAction SQA WITH(NOLOCK) 
			ON SQA.SurveyQuestionID = SQ.SurveyQuestionID 
		INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK) 
			ON SIT.SurveyInputTypeID = SQ.SurveyInputTypeID		
		LEFT JOIN dbo.CandidateRepliedWith CRW WITH(NOLOCK)
			ON CRW.SurveyQuestionID = SQ.SurveyQuestionID and CRW.CandidateID = @CandidateID		
		WHERE SQA.ActionID = @ActionID AND SQ.CompanyID=@CompanyID 
		ORDER BY SQA.SurveyQuestionID ASC
		
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

