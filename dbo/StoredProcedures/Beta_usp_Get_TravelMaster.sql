


CREATE PROCEDURE [Beta_usp_Get_TravelMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.TravelMaster
	-- Parameters	: Exec [usp_Get_TravelMaster]  1
-- =============================================
 -- Parameters for TravelMaster table
	@CompanyID tinyint=1
	,@TravelID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				TravelID, 
  				WillingToTravelText
  		FROM dbo.TravelMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	TravelID= @TravelID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

