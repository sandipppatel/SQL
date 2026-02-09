
CREATE PROCEDURE [Beta_usp_Career_Verify_CandidateTwoFactorAuthentication]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 15-12-2020
-- Description:	Validate validation code
-- =============================================
@CandidateID AS INT = NULL,
@Code AS NVARCHAR(10) = NULL,
@ExpiredMinute AS INT = 0
AS
BEGIN
	DECLARE @Exists BIT = 0
	
	SET NOCOUNT ON;
	BEGIN TRY		
		
		IF @ExpiredMinute=0 OR @ExpiredMinute IS NULL
			BEGIN
				SELECT @ExpiredMinute=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='TwoFactor.VerificationCode.ExpiredMinute'
			END

		IF EXISTS(SELECT * FROM CandidateTwoFactorAuthentication vc WITH(NOLOCK) 
				WHERE vc.Code = @Code AND vc.CandidateID = @CandidateID AND DATEADD(mi, @ExpiredMinute, vc.DateGeneratedUtc) >= getutcdate())
			BEGIN
				SET @Exists = 1
			END
		ELSE
			BEGIN
				SET @Exists = 0
			END

		SELECT @Exists AS IsValid;
	END TRY
		BEGIN CATCH
			IF @@TRANCOUNT > 0
				ROLLBACK TRANSACTION;
			EXEC uspErrorHandling;
		END CATCH;
SET NOCOUNT OFF;
END

GO

