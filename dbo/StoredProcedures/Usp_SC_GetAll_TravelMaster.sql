

CREATE PROCEDURE [Usp_SC_GetAll_TravelMaster]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 16 SEPT 2022
-- Description	: Get all travel Level
-- =============================================
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY
		SELECT TravelID 
  			,WillingToTravelText  				
  		FROM TravelMaster WITH(NOLOCK)	
		ORDER BY TravelID ASC
    END TRY
    BEGIN CATCH
        EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

