
-- =============================================
-- Author:		Suchit
-- Create date: 16-04-2023
-- Description:	Get Candidate Flag
-- EXEC Usp_SC_Get_CandidateFlag 12494, 11
-- =============================================
CREATE PROCEDURE [Usp_SC_Get_CandidateFlag]
@CandidateID INT = NULL,
@FlagID INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY		 
		SELECT
			TOP 1 CandidateID, FlagID, Comment, CandidateFlagID, CreatedDate
			FROM CandidateFlag WITH(NOLOCK) 
		WHERE CandidateID = @CandidateID AND FlagID = @FlagID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

