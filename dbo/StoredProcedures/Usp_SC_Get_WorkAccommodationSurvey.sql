
CREATE PROCEDURE [Usp_SC_Get_WorkAccommodationSurvey]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 12-06-2023
-- Description:	Get Work Accommodation Survey
-- EXEC Usp_SC_Get_WorkAccommodationSurvey 12494
-- =============================================
@CandidateID AS INT = 12494
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY 

		SELECT
			CQM.CandidateQuestionID
		   ,CQM.CandidateQuestionCategoryID
		   ,CQM.QuestionName
		   ,CQM.Options		   
		   ,CQCM.CategoryName
		   ,CQCM.ActionName 
		   ,CQT.SubmittedAnswer
		   ,CQT.SubmittedComment
		FROM CandidateQuestionMaster AS CQM WITH (NOLOCK)
		INNER JOIN CandidateQuestionCategoryMaster AS CQCM WITH (NOLOCK) 
			ON CQCM.CandidateQuestionCategoryID = CQM.CandidateQuestionCategoryID
		LEFT JOIN CandidateQuestionTxn CQT WITH (NOLOCK)
			ON CQM.CandidateQuestionID = CQT.CandidateQuestionID AND CQT.CandidateID = @CandidateID		 
		WHERE CQCM.IsActive = 1
		AND CQM.IsActive = 1;
		 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

