CREATE PROCEDURE [usp_Delete_TravelMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-01-2016
-- Description	: Delete dbo.TravelMaster
-- Parameters	: Exec [usp_Delete_TravelMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for TravelMaster table
	@TravelID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TravelMaster WITH(NOLOCK)
				WHERE TravelID = @TravelID
				)
		BEGIN
			DELETE
			FROM TravelMaster
			WHERE TravelID = @TravelID

			SET @ID = @TravelID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

