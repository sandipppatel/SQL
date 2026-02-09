


CREATE PROCEDURE [Beta_usp_Delete_EmploymentProjectStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.EmploymentProjectStatusMaster
	-- Parameters	: Exec [usp_Delete_EmploymentProjectStatusMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for EmploymentProjectStatusMaster Table 
	@CompanyID tinyint=1
	,@EmploymentProjectStatusMasterID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmploymentProjectStatusMaster WITH(NOLOCK)
				WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM EmploymentProjectStatusMaster
			WHERE EmploymentProjectStatusMasterID = @EmploymentProjectStatusMasterID AND CompanyID=@CompanyID

			SET @ID = @EmploymentProjectStatusMasterID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

