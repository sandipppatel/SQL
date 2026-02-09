

CREATE PROCEDURE [Usp_IU_CandidateMigrateTxn] 
-- =============================================
-- Author:		Sandip Patel	 
-- Create date: 05 Oct 2020
-- Description:	save Candidate migration detail for tracking.
-- EXEC [dbo].[Usp_IU_CandidateMigrateTxn]   12415 
-- =============================================
-- Add the parameters for the stored procedure here
@CandidateMigrateTxnID INT  = 0
,@CandidateID  int = 0 
,@IsMoved bit = 0
,@SACandidateID int = 0 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION
 
		  IF NOT EXISTS(Select 1 from [dbo].[CandidateMigrateTxn] WITH(NOLOCK) WHERE CandidateID = @CandidateID) AND @CandidateMigrateTxnID = 0
			 BEGIN
		  		INSERT INTO [dbo].[CandidateMigrateTxn]
						 ([CandidateID]
						 ,[IsMoved]
						 ,[CreatedDate])
					VALUES
						 (@CandidateID
						 ,@IsMoved
						 ,Getdate())
				END
			 ELSE 
				BEGIN
				    UPDATE [dbo].[CandidateMigrateTxn]
					   SET ISMOVED = @IsMoved,
							 MovedDate = getdate(),
							 SACandidateID = @SACandidateID
					   WHERE CandidateID = @CandidateID
						  AND CandidateMigrateTxnID = @CandidateMigrateTxnID
				END

		COMMIT TRANSACTION
		RETURN;
	END TRY
	BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN				
				ROLLBACK TRANSACTION
			END
			EXEC uspErrorHandling;
	END CATCH
END

GO

