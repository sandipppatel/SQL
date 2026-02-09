
CREATE PROCEDURE [Beta_Usp_Get_EventGalleryFile]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 16-Oct-2019
	-- Description	: get Event Gallery File / status change to inactive.
	-- Execution    : Exec [Beta_Usp_Get_EventGalleryFile]
	-- =============================================
	@EventGalleryFileTxnId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			
		IF (@EventGalleryFileTxnId > 0)
		BEGIN
			SELECT EventGalleryFileTxnID
				,MediaMasterID
				,[FileName]
				,FileType
				,FileExtension
				,FileContent
			FROM EventGalleryFileTxn WITH (NOLOCK)
			WHERE EventGalleryFileTxnID = @EventGalleryFileTxnId
			
		END;
		
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
		SELECT 0
	END CATCH;
END;

GO

