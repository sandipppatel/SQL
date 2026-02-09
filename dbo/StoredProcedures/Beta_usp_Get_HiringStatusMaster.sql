



CREATE PROCEDURE [Beta_usp_Get_HiringStatusMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.HiringStatusMaster
	-- Parameters	: Exec [usp_Get_HiringStatusMaster] @HiringStatusID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for HiringStatusMaster Table
	@CompanyID TINYINT=NULL
	,@HiringStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				HiringStatusID, 
  				HiringStatusText
  		FROM dbo.HiringStatusMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 HiringStatusID= @HiringStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

