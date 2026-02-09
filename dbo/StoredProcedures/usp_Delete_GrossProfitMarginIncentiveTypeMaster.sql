CREATE PROCEDURE [usp_Delete_GrossProfitMarginIncentiveTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.GrossProfitMarginIncentiveTypeMaster
-- Parameters	: Exec [usp_Delete_GrossProfitMarginIncentiveTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for GrossProfitMarginIncentiveTypeMaster Table 
	@GPMIncentiveTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM GrossProfitMarginIncentiveTypeMaster WITH(NOLOCK)
				WHERE GPMIncentiveTypeID = @GPMIncentiveTypeID
				)
		BEGIN
			DELETE
			FROM GrossProfitMarginIncentiveTypeMaster
			WHERE GPMIncentiveTypeID = @GPMIncentiveTypeID

			SET @ID = @GPMIncentiveTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

