CREATE PROCEDURE [usp_Get_EmploymentProjectStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.EmploymentProjectStatusMaster
-- Parameters	: Exec [usp_Get_EmploymentProjectStatusMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmploymentProjectStatusMaster Table
 @EmploymentProjectStatusMasterID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmploymentProjectStatusMasterID, 
  				EmploymentProjectStatusText
  		FROM dbo.EmploymentProjectStatusMaster WITH(NOLOCK)
  		WHERE EmploymentProjectStatusMasterID= @EmploymentProjectStatusMasterID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

