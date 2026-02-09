CREATE PROCEDURE [Beta_Usp_Delete_MediaFile]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 18-Oct-2019
	-- Description	: Delete Media File / status change to inactive.
	-- Execution    : Exec [Beta_Usp_Delete_MediaFile]
	-- =============================================
	@MediaFileTxnId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@MediaFileTxnId <> 0)
		BEGIN
			DELETE FROM MediaFileTxn WHERE MediaFileTxnId = @MediaFileTxnId;
			--UPDATE  EventGalleryFileTxn 
			--SET IsActive = 0 WHERE EventGalleryFileTxnID = @EventGalleryFileTxnId
			
		END;
		
		SELECT @MediaFileTxnId
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

