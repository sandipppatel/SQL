


-- =============================================
-- Author:		Haresh Kyada
-- Create date: 07/25/2023
-- Description:	Delete Jobseeker reference
-- =============================================
CREATE PROCEDURE [Usp_SC_JobSeeker_Delete_CandidateReference]
@CandidateRefID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		DELETE FROM CandidateReference WHERE CandidateRefID = @CandidateRefID;
		SELECT  @CandidateRefID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

