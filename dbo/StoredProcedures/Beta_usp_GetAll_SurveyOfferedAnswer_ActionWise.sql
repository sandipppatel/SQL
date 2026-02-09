

CREATE PROCEDURE [Beta_usp_GetAll_SurveyOfferedAnswer_ActionWise]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 03/08/2019
	-- Description	: Get All Record Question on surevey 
	--Parameters	: Exec [Beta_usp_GetAll_SurveyOfferedAnswer_ActionWise] 
-- =============================================
@ActionID INT=0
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
				SET @ActionID=3 --default submission 
			END

		SELECT 
			SQ.CompanyID			
			,SQ.SurveyQuestionID
			,SQ.QuestionText
			,SOA.SurveyOfferedAnswerID
			,SOA.OfferedAnswerText
			,SurveyActionID=SQA.ActionID
			,SIT.SurveyInputTypeName
		FROM dbo.SurveyQuestion SQ WITH(NOLOCK) 
		LEFT JOIN dbo.SurveyOfferedAnswer SOA WITH(NOLOCK) 
			ON SOA.SurveyQuestionID = SQ.SurveyQuestionID 
		INNER JOIN dbo.SurveyQuestionAction SQA WITH(NOLOCK) 
			ON SQA.SurveyQuestionID = SQ.SurveyQuestionID 
		INNER JOIN dbo.SurveyInputTypes SIT WITH(NOLOCK) 
			ON SIT.SurveyInputTypeID = SQ.SurveyInputTypeID					
		WHERE SQA.ActionID = @ActionID AND SQ.CompanyID=@CompanyID
		ORDER BY SQA.SurveyQuestionID ASC
		
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

