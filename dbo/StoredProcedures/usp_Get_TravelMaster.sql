CREATE PROCEDURE [usp_Get_TravelMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-01-2016
-- Description	: Get Single Record of dbo.TravelMaster
-- Parameters	: Exec [usp_Get_TravelMaster]  1
-- =============================================
 -- Parameters for TravelMaster table
 @TravelID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				TravelID, 
  				WillingToTravelText
  		FROM dbo.TravelMaster WITH(NOLOCK)
  		WHERE TravelID= @TravelID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

