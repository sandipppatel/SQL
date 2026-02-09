
CREATE PROCEDURE [USP_RTN_GetCandidateSummary] 
/*
=====================================================
Author			 :	Sandip Patel
Created ON.	 :	31/10/2018
Description	 :	Fetch Multiple table records. 1 - Candidate Profile, 2 - Job Activity Counts, 3 - Recommended Jobs, and 4 - Upcoming Interview
Parameter	:	
EXEC [dbo].[USP_RTN_GetCandidateSummary] @CandidateID = 1242383
======================================================
*/
 @CandidateID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON;
	IF(@CandidateID > 0)
		BEGIN
		  
			 DECLARE @Email varchar(250)= ''    			
			 Select @Email = Email from CandidateMaster WITH(NOLOCK) Where CandidateID = @CandidateID

			 EXEC  Usp_RTN_Get_CandidateDetail @CandidateID, @Email  
			 
			 EXEC usp_RTN_CandidateRequirementActivityCount 	@CandidateID  
		 
			 EXEC Usp_RTN_CareerPage_RequirementSearchByCandidate @CandidateID, 1,100000  

			 EXEC Usp_RTN_Get_UpcommingInterviewReminderByCandidateID @CandidateID

		END				
	
    SET NOCOUNT OFF;
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

