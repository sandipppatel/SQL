
CREATE PROCEDURE [Beta_Usp_Career_U_CandidateProfile]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 25-Nov-2019
-- Description	: Update Profile By Candidate 
-- Parameters	: Exec [Beta_Usp_Career_U_CandidateProfile] 
-- =============================================
-- Add the parameters for the stored procedure here		
	   	  
	  @CandidateID int =0	 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	BEGIN TRANSACTION
	
			UPDATE CandidateMaster
			SET ProfileUpdateDateByCandidate = GETDATE()
			WHERE CandidateID = @CandidateID

			Insert Into CandidateProfileUpdateLogTxn(CandidateID,ModifiedDate)
			Values(@CandidateID,GETDATE())

	COMMIT TRANSACTION

	IF @@TRANCOUNT =0 
	   BEGIN
	   	SELECT  @CandidateID 
	   END
     
	SET NOCOUNT OFF;
	END TRY       
	   BEGIN CATCH
	   	IF @@TRANCOUNT > 0 
		  BEGIN
			 ROLLBACK TRANSACTION;
		  END
		  EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

