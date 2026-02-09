



CREATE PROCEDURE [Beta_usp_Get_RegionMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.RegionMaster
	-- Parameters	: Exec [usp_Get_RegionMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for RegionMaster Table
	@CompanyID tinyint=1
	,@RegionID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				RegionID, 
  				RegionName, 
				CountryID				 				
  		FROM dbo.RegionMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 RegionID= @RegionID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

