CREATE PROCEDURE [usp_Delete_HumanRaceMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.HumanRaceMaster
-- Parameters	: Exec [usp_Delete_HumanRaceMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HumanRaceMaster Table 
	@HumanRaceID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HumanRaceMaster WITH(NOLOCK)
				WHERE HumanRaceID = @HumanRaceID
				)
		BEGIN
			DELETE
			FROM HumanRaceMaster
			WHERE HumanRaceID = @HumanRaceID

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

