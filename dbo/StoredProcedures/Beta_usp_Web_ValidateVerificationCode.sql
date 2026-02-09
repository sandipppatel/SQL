-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04-12-2020
-- Description:	Validate validation code
-- =============================================
CREATE PROCEDURE [Beta_usp_Web_ValidateVerificationCode]
@UserID AS INT = NULL,
@Code AS NVARCHAR(10) = NULL,
@ExpiredMinute AS INT = NULL
AS
BEGIN
DECLARE @Exists BIT = 0
SET NOCOUNT ON;
	BEGIN TRY		
		IF EXISTS(SELECT * FROM VerificationCode vc WITH(NOLOCK) WHERE vc.Code = @Code AND vc.UserID = @UserId AND DATEADD(mi, @ExpiredMinute, vc.DateGeneratedUtc) >= getutcdate())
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

