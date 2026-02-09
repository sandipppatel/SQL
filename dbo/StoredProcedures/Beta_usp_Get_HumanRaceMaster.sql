


CREATE PROCEDURE [Beta_usp_Get_HumanRaceMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.HumanRaceMaster
	-- Parameters	: Exec [usp_Get_HumanRaceMaster] @HumanRaceID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for HumanRaceMaster Table
	@CompanyID TINYINT=NULL
	,@HumanRaceID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				HumanRaceID, 
  				HumanRaceText
  		FROM dbo.HumanRaceMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 HumanRaceID= @HumanRaceID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

