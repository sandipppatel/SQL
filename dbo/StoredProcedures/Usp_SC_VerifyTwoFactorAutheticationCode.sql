
CREATE PROCEDURE [Usp_SC_VerifyTwoFactorAutheticationCode]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 16-02-2024
-- Description	: Generate Two Factor Authetication Code
-- EXEC command	: Exec [Usp_SC_VerifyTwoFactorAutheticationCode] 1248659
-- =============================================
-- Add the parameters for the stored procedure here		 
@CandidateId int = 0 
AS
	BEGIN
	BEGIN TRY

		SET NOCOUNT ON; 
		IF EXISTS (SeLect top 1 CandidateID from CandidateTwoFactorAuthentication With (NOLOCK) Where CandidateID = @CandidateId)
			BEGIN
				Select Top 1 Code as VerificationCode,DateGeneratedUtc from CandidateTwoFactorAuthentication With (NOLOCK) Where CandidateID = @CandidateId
			END        
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
	END;

GO

