


CREATE PROCEDURE [Beta_usp_Delete_TravelMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.TravelMaster
	-- Parameters	: Exec [usp_Delete_TravelMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for TravelMaster table
	@CompanyID tinyint=1
	,@TravelID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TravelMaster WITH(NOLOCK)
				WHERE TravelID = @TravelID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM TravelMaster
			WHERE TravelID = @TravelID AND CompanyID=@CompanyID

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

