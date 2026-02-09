CREATE PROCEDURE [Beta_Usp_App_Career_Generate_CandidateTwoFactorAuthentication]

-- =============================================
-- Author:	surbhi yadav	
-- Create date: 1/12/2021 
-- Description:	Generate Verification Code
-- Parameters:  EXEC [Beta_Usp_App_Career_Generate_CandidateTwoFactorAuthentication] 6446,00345661
-- =============================================
@CandidateID AS INT = NULL
--
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT=0;		
		DECLARE @Code AS NVARCHAR(10) = NULL

		SELECT @Code = LEFT(CAST(RAND()*1000000000+999999 AS INT),6)
		IF(EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID= @CandidateID))
			BEGIN
				BEGIN TRANSACTION;
					UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET [Code] = @Code
					,[DateGeneratedUtc] = GETUTCDATE()
					 WHERE CandidateID= @CandidateID

					 
				COMMIT TRANSACTION;
				EXEC [Beta_Usp_App_Career_Notification_AuthenticationCode]
					 @CandidateID = @CandidateID		
			
		SELECT @Code AS TwoFactorCode,1 AS Status , 'Two-factor Authentication code is successfully sent' AS Message;
		END;

	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
			SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 237);
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

