CREATE PROCEDURE [Usp_Get_RoleMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: RoleMaster for individual RoleID
	--Parameters	: Exec [Usp_Get_RoleMaster] @RoleID=1
	-- =============================================
	@RoleID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RoleID
			,RoleName
		FROM RoleMaster WITH (NOLOCK)
		WHERE RoleID = @RoleID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

