CREATE PROCEDURE [usp_Get_GrossProfitMarginIncentiveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Get Single Record of dbo.GrossProfitMarginIncentiveTypeMaster
-- Parameters	: Exec [usp_Get_GrossProfitMarginIncentiveTypeMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for GrossProfitMarginIncentiveTypeMaster Table
 @GPMIncentiveTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				GPMIncentiveTypeID, 
  				GPMIncentiveTypeText
  		FROM dbo.GrossProfitMarginIncentiveTypeMaster WITH(NOLOCK)
  		WHERE GPMIncentiveTypeID= @GPMIncentiveTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

