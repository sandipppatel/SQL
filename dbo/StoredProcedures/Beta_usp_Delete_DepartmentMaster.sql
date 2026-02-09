


CREATE PROCEDURE [Beta_usp_Delete_DepartmentMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Created On	: 09/22/2017
-- Description	: Delete dbo.DepartmentMaster
-- Parameters	: Exec [usp_Delete_DepartmentMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 	@CompanyID TINYINT=NULL
	,@DepartmentID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DepartmentMaster WITH(NOLOCK)
				WHERE DepartmentID = @DepartmentID and CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM DepartmentMaster
			WHERE CompanyID=@CompanyID AND DepartmentID = @DepartmentID 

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

