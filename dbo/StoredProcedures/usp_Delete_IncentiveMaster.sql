CREATE PROCEDURE [usp_Delete_IncentiveMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.IncentiveMaster
-- Parameters	: Exec [usp_Delete_IncentiveMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for IncentiveMaster Table 
	@IncentiveID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IncentiveMaster WITH(NOLOCK)
				WHERE IncentiveID = @IncentiveID
				)
		BEGIN
			DELETE
			FROM IncentiveMaster
			WHERE IncentiveID = @IncentiveID

			SET @ID = @IncentiveID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

