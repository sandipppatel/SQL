

CREATE PROCEDURE [Beta_usp_Get_Permission]
	-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- Parameters	: Exec [usp_Delete_Permission] 0
-- return value : null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for Permission table
	@PermissionID INT = 0 
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PermissionID
			,PermissionDescription,WebArea,MenuID
		FROM Permission WITH (NOLOCK)
		WHERE PermissionID = @PermissionID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

