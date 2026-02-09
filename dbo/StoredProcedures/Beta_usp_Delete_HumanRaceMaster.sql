


CREATE PROCEDURE [Beta_usp_Delete_HumanRaceMaster]
-- =============================================
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.HumanRaceMaster
	-- Parameters	: Exec [usp_Delete_HumanRaceMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HumanRaceMaster Table 
	@CompanyID tinyint=1
	,@HumanRaceID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HumanRaceMaster WITH(NOLOCK)
				WHERE HumanRaceID = @HumanRaceID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM HumanRaceMaster
			WHERE HumanRaceID = @HumanRaceID AND CompanyID=@CompanyID

			SET @ID = @HumanRaceID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

