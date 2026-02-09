


CREATE PROCEDURE [Beta_usp_Get_EmploymentProjectStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.EmploymentProjectStatusMaster
	-- Parameters	: Exec [usp_Get_EmploymentProjectStatusMaster] 1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for EmploymentProjectStatusMaster Table
	@CompanyID TINYINT=NULL
	,@EmploymentProjectStatusMasterID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				EmploymentProjectStatusMasterID, 
  				EmploymentProjectStatusText
  		FROM dbo.EmploymentProjectStatusMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 EmploymentProjectStatusMasterID= @EmploymentProjectStatusMasterID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

