
CREATE PROCEDURE[Usp_SC_SupportProvider_IU_ResetPassword]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 24 May 2023
-- Description	: update support provider user password-
@UserID INT = 0,
@PasswordHashEncoded NVARCHAR(4000) = NULL,
@Salt AS VARBINARY(32) = NULL,
@TalentChannelID AS INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		DECLARE @ID INT = 0
			   ,@Pwd VARCHAR(100) = NULL
			   ,@Email VARCHAR(255) = NULL;
		IF (@UserID <> 0
			AND @UserID IS NOT NULL
			AND @PasswordHashEncoded IS NOT NULL
			AND @Salt IS NOT NULL)
			BEGIN			
					UPDATE [dbo].[UserMaster]
					SET PasswordHashEncoded = @PasswordHashEncoded
					   ,Salt = @Salt
					WHERE UserID = @UserID;
					SET @ID = @UserID;
			END
		SELECT @ID;
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	END CATCH;
END;

GO

