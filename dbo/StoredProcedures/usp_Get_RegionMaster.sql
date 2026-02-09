


CREATE PROCEDURE [usp_Get_RegionMaster]
-- =============================================
-- Author		: Nehal T
-- Create date	: 06-21-2016
-- Description	: Get Single Record of dbo.RegionMaster
-- Parameters	: Exec [usp_Get_RegionMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for RegionMaster Table
 @RegionID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				RegionID, 
  				RegionName  				
  		FROM dbo.RegionMaster WITH(NOLOCK)
  		WHERE RegionID= @RegionID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

