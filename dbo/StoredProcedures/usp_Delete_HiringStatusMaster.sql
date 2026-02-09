CREATE PROCEDURE [usp_Delete_HiringStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.HiringStatusMaster
-- Parameters	: Exec [usp_Delete_HiringStatusMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for HiringStatusMaster Table 
	@HiringStatusID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM HiringStatusMaster WITH(NOLOCK)
				WHERE HiringStatusID = @HiringStatusID
				)
		BEGIN
			DELETE
			FROM HiringStatusMaster
			WHERE HiringStatusID = @HiringStatusID

			SET @ID = @HiringStatusID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

