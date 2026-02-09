CREATE PROCEDURE [usp_Get_HumanRaceMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.HumanRaceMaster
-- Parameters	: Exec [usp_Get_HumanRaceMaster] @HumanRaceID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for HumanRaceMaster Table
 @HumanRaceID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				HumanRaceID, 
  				HumanRaceText
  		FROM dbo.HumanRaceMaster WITH(NOLOCK)
  		WHERE HumanRaceID= @HumanRaceID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

