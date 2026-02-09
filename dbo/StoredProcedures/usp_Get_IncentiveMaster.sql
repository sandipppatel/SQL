CREATE PROCEDURE [usp_Get_IncentiveMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.IncentiveMaster
-- Parameters	: Exec [usp_Get_IncentiveMaster] @IncentiveID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for IncentiveMaster Table
 @IncentiveID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				IncentiveID, 
  				IncentiveTitle,
  				IncentiveDescription
  		FROM dbo.IncentiveMaster WITH(NOLOCK)
  		WHERE IncentiveID= @IncentiveID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

