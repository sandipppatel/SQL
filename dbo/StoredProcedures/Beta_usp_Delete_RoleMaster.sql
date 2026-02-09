

CREATE PROCEDURE [Beta_usp_Delete_RoleMaster]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 01-01-2018
	-- Description	: Delete RoleMaster for individual 
	--Parameters	: Exec [Usp_Delete_RoleMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@RoleID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM RoleMaster WITH (NOLOCK)
				WHERE RoleID = @RoleID
				)
		BEGIN
			DELETE FROM RolePermission WHERE Roleid = @RoleID
			DELETE
			FROM RoleMaster
			WHERE RoleID = @RoleID

			SET @ID = @RoleID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

