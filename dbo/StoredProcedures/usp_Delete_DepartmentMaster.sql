CREATE PROCEDURE [usp_Delete_DepartmentMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.DepartmentMaster
-- Parameters	: Exec [usp_Delete_DepartmentMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for DepartmentMaster Table 
	@DepartmentID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DepartmentMaster WITH(NOLOCK)
				WHERE DepartmentID = @DepartmentID
				)
		BEGIN
			DELETE
			FROM DepartmentMaster
			WHERE DepartmentID = @DepartmentID

			SET @ID = @DepartmentID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

