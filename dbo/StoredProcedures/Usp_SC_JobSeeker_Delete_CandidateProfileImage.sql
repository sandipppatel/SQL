
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 17-04-2023
-- Description:	Delete Jobseeker Profile Image
-- =============================================
CREATE PROCEDURE [Usp_SC_JobSeeker_Delete_CandidateProfileImage]
@CandidateID INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY 
		DELETE FROM CandidateProfileImage WHERE CandidateID = @CandidateID;
		SELECT  @CandidateID;
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

