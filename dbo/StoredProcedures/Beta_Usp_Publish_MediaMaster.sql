CREATE PROCEDURE [Beta_Usp_Publish_MediaMaster]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 06-Nov-2019
	-- Description	: Publish media master/ status change to Published.
	-- Execution    : Exec [Beta_Usp_Publish_MediaMaster]
	-- =============================================
	@MediaMasterID INT = 0,
	@ModifiedBy INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@MediaMasterID <> 0)
		BEGIN
			UPDATE  MediaMaster 
			SET MediaStatusID = 2 ,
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

