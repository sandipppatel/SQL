
CREATE PROCEDURE [Beta_usp_Career_Generate_CandidateTwoFactorAuthentication]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 15-12-2020
-- Description:	Generate Verification Code
-- Beta_usp_Career_Generate_CandidateTwoFactorAuthentication 6446,003456
-- =============================================
@CandidateID AS INT = NULL,
@Code AS NVARCHAR(10) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT=0;		
		
		IF(EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID= @CandidateID))
			BEGIN
				BEGIN TRANSACTION;
					UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET [Code] = @Code
					,[DateGeneratedUtc] = GETUTCDATE()
					 WHERE CandidateID= @CandidateID
				COMMIT TRANSACTION;		
			END;
		SELECT @ID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

