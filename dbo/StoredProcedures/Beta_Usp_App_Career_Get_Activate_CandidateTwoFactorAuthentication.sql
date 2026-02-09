CREATE PROCEDURE [Beta_Usp_App_Career_Get_Activate_CandidateTwoFactorAuthentication]
-- =============================================
-- Author:		Surbhi Yadav
-- Create date: 1/13/2021 
-- Description:	Generate Verification Code
-- Beta_usp_Career_Get_Activate_CandidateTwoFactorAuthentication 3456
-- =============================================

@CandidateID AS INT = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT;		
		
		SELECT CandidateTwoFactorAuthenticationID,CandidateID,IsActivate,IsUsingEmail,IsUsingSMS,Code,DateGeneratedUtc
		FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID = @CandidateID
			
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

