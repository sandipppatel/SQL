


CREATE PROCEDURE [Beta_usp_Delete_Permission]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: current this table is not used at any related this is used for dynamic permission for user 
--					need to access action and controller method
-- Parameters	: Exec [usp_Delete_Permission] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for Permission table
	@PermissionID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM Permission WITH(NOLOCK)
				WHERE PermissionID = @PermissionID
				)
		BEGIN
			DELETE
			FROM Permission
			WHERE PermissionID = @PermissionID

			SET @ID = @PermissionID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

