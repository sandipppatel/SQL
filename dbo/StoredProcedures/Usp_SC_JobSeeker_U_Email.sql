


CREATE PROCEDURE [Usp_SC_JobSeeker_U_Email]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-11-2022
-- Description:	Update job seeker email
-- =============================================
@CandidateID AS INT = NULL,
@NewEmail AS VARCHAR(255) = NULL,
@CurrentEmail AS VARCHAR(255) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION; 
			IF NOT EXISTS (SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email = @NewEmail)
				BEGIN			
					UPDATE CandidateMaster SET Email = @NewEmail WHERE CandidateID = @CandidateID AND Email = @CurrentEmail
				END;
		COMMIT TRANSACTION;
	SELECT @CandidateID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

