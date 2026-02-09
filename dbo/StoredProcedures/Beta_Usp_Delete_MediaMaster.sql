CREATE PROCEDURE [Beta_Usp_Delete_MediaMaster]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 24-Sep-2019
	-- Description	: Delete media master/ status change to inactive.
	-- Execution    : Exec [Beta_Usp_Delete_MediaMaster]
	-- =============================================
	@MediaMasterID INT = 0,
	@ModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@MediaMasterID <> 0)
		BEGIN
			UPDATE  MediaMaster SET 
			MediaStatusID = 3,
			ModifiedBy = @ModifiedBy,
			ModifiedDate = GETDATE() 
			WHERE MediaMasterID = @MediaMasterID
			
		END;
		
		SELECT @MediaMasterID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

