CREATE PROCEDURE [Usp_IU_RoleMaster]
-- =============================================
-- Author		: Nikita Shah
-- Create date	: 21-01-2016
-- Description	: Insert or update RoleMaster for individual 
/*
	Parameters	: Exec [Usp_IU_RoleMaster] 1,N'Admin'
*/
-- =============================================
	@RoleID INT = 0
	,@RoleName VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				NOT EXISTS (
					SELECT 1
					FROM RoleMaster WITH (NOLOCK)
					WHERE RoleID = @RoleID
					)
				)
		BEGIN
			INSERT INTO [dbo].RoleMaster (RoleName)
			VALUES (@RoleName)

			SET @ID = IDENT_CURRENT('RoleMaster')
		END
		ELSE
		BEGIN
			UPDATE [dbo].RoleMaster
			SET RoleName = @RoleName
			WHERE RoleID = @RoleID

			SET @ID = @RoleID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

