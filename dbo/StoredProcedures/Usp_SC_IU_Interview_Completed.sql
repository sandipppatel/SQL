

CREATE PROCEDURE [Usp_SC_IU_Interview_Completed]
--==============================================  
/*  
 Author  : Haresh Kyada  
 Created On : 26 JUL 2022  
 Description : Update interview result status completed  
 Parameters : EXEC [dbo].[Usp_SC_IU_Interview_Completed]  
      
*/
--==============================================  
@InterviewID INT = 0,
@InterviewDetailID INT = 0,
@InterviewComment VARCHAR(200) = NULL,
@InterviewResultID INT = 0,
@InterviewAppeal INT = 0,
@UserID INT = 0,
@CompanyID INT = 1
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED  
		SET NOCOUNT ON;
		DECLARE @MultipleSelectionID INT = 0;

		SET @MultipleSelectionID = (SELECT
				MultipleSelectionID
			FROM InterviewTXN
			WHERE InterviewID = @InterviewID)

		UPDATE [dbo].InterviewMaster
		SET InterviewAppeal = @InterviewAppeal
		   ,InterviewResultID = @InterviewResultID
		   ,InterviewComment = @InterviewComment
		   ,CompanyID = @CompanyID
		WHERE InterviewID = @InterviewID;

		UPDATE [dbo].InterviewDetail
		SET InterviewAppeal = @InterviewAppeal
		   ,InterviewResultID = @InterviewResultID
		   ,InterviewComment = @InterviewComment
		   ,CompanyID = @CompanyID
		WHERE InterviewDetailID = @InterviewDetailID
		AND InterviewID = @InterviewID;

		EXEC [dbo].[Usp_SC_I_JobHistoryOverview] @MultipleSelectionID
												,'Interview - Completed'
												,@UserID
												,@InterviewComment;

		SELECT
			@InterviewDetailID;

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
END;

GO

