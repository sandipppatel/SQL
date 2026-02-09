


CREATE PROCEDURE [Beta_usp_Get_FlagMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.FlagMaster
	-- Parameters	: Exec [usp_Get_FlagMaster] @FlagID=1
						
-- =============================================
 -- Parameters for FlagMaster Table
	@CompanyID TINYINT=NULL
	,@FlagID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				FlagID, 
  				FlagName
  		FROM dbo.FlagMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 FlagID= @FlagID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

