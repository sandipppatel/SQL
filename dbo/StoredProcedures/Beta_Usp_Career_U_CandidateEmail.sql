
CREATE PROCEDURE [Beta_Usp_Career_U_CandidateEmail]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 07-SEPT-2019
-- Description	: Update Profile Email By Candidate 
-- Parameters	: Exec [Beta_Usp_Career_U_CandidateEmail] 
-- =============================================
-- Add the parameters for the stored procedure here		
	   	  
	  @CandidateID int = 0,
	  @Email Varchar(250) = NULL	 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	BEGIN TRANSACTION
	
			UPDATE CandidateMaster
			SET Email = @Email
			WHERE CandidateID = @CandidateID			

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

