CREATE PROCEDURE [Beta_usp_Get_RoleMaster]
	-- =============================================
	-- Author: Haresh Kyada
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
			,CompanyUserTypeID
		FROM RoleMaster WITH (NOLOCK)
		WHERE RoleID = @RoleID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

