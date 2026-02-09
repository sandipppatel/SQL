
-- =========================================================
-- Author:		 Sunil Patel
-- Create date:  16/02/2022
-- Description:	 Disable JobCollection record
-- EXEC command: USP_SC_U_DisableScannedJob 1
-- ==========================================================
CREATE PROCEDURE[USP_SC_U_DisableScannedJob]
@JobCollectionId INT 
AS
BEGIN	
	BEGIN TRY
	SET NOCOUNT ON;				
		BEGIN TRANSACTION
				
			UPDATE JobCollection 
					 SET IsActive = 0
					 WHERE JobCollectionId = @JobCollectionId
	
		SELECT @@ROWCOUNT		
		COMMIT TRANSACTION;
			 
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
		       ROLLBACK TRANSACTION; 
		EXEC dbo.Usperrorhandling;
	 SELECT 0;
	END CATCH;
    SET NOCOUNT OFF;
END

GO

