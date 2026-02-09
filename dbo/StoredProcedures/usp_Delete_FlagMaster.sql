CREATE PROCEDURE [usp_Delete_FlagMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.FlagMaster
-- Parameters	: Exec [usp_Delete_FlagMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for FlagMaster Table 
	@FlagID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM FlagMaster WITH(NOLOCK)
				WHERE FlagID = @FlagID
				)
		BEGIN
			DELETE
			FROM FlagMaster
			WHERE FlagID = @FlagID

			SET @ID = @FlagID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

