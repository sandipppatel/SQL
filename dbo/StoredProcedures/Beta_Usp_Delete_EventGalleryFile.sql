
CREATE PROCEDURE [Beta_Usp_Delete_EventGalleryFile]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 16-Oct-2019
	-- Description	: Delete Event Gallery File / status change to inactive.
	-- Execution    : Exec [Beta_Usp_Delete_EventGalleryFile]
	-- =============================================
	@EventGalleryFileTxnId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@EventGalleryFileTxnId > 0)
		BEGIN
			DELETE FROM EventGalleryFileTxn WHERE EventGalleryFileTxnID = @EventGalleryFileTxnId;
			--UPDATE  EventGalleryFileTxn 
			--SET IsActive = 0 WHERE EventGalleryFileTxnID = @EventGalleryFileTxnId
			
		END;
		
		SELECT @EventGalleryFileTxnId
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

