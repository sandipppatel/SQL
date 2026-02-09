CREATE PROCEDURE [Usp_Delete_IntensityMaster]
	-- =============================================
	-- Author: Nehal
	-- Create date	: 18-01-2016
	-- Description	: Delete IntensityMaster for individual 
	--Parameters	: Exec [Usp_Delete_IntensityMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@IntensityMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IntensityMaster
				WHERE IntensityMasterID = @IntensityMasterID
				)
		BEGIN
			DELETE
			FROM IntensityMaster
			WHERE IntensityMasterID = @IntensityMasterID

			SET @ID = @IntensityMasterID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

