-- =============================================
-- Author:		Haresh Kyada
-- Create date: 04-12-2020
-- Description:	Generate Verification Code
-- Usp_Web_GenerateVerificationCode 6446,003456
-- =============================================
CREATE PROCEDURE [Beta_usp_Web_GenerateVerificationCode]
@UserID AS INT = NULL,
@Code AS NVARCHAR(10) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT;		
		
		IF(NOT EXISTS (SELECT TOP (1) 1 FROM VerificationCode WITH(NOLOCK) WHERE UserID = @UserID))
			BEGIN
				BEGIN TRANSACTION;
					INSERT INTO [dbo].[VerificationCode]
						([UserID]
						,[Code]
						,[DateGeneratedUtc])
					VALUES
						(@UserID
						,@Code
						,GETUTCDATE())
				COMMIT TRANSACTION;
			END;
		ELSE
			BEGIN
				BEGIN TRANSACTION;
					UPDATE [dbo].[VerificationCode]
					SET [Code] = @Code
					,[DateGeneratedUtc] = GETUTCDATE()
					 WHERE UserID = @UserID
				COMMIT TRANSACTION;		
			END;
		
		
		SET @ID = IDENT_CURRENT('VerificationCode');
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

