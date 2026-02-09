CREATE PROCEDURE [Beta_Usp_Update_MediaSort]
	-- =============================================
	-- Author: Apeksha Patel
	-- Create date	: 19-Aug-2019
	-- Description	: Update sorting order of Media 
	-- Execution    : Exec [Beta_Usp_Update_MediaSort] @MediaMasterID=1
	-- =============================================
	@MediaMasterID INT = 0,
	@SortId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF (@SortId <> 0)
		BEGIN
			UPDATE  MediaMaster SET SortId = @SortId WHERE MediaMasterID = @MediaMasterID
			
		END;
		
		SELECT @MediaMasterID
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END;

GO

