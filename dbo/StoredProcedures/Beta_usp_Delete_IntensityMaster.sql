

CREATE PROCEDURE [Beta_usp_Delete_IntensityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete IntensityMaster for individual 
	--Parameters	: Exec [Usp_Delete_IntensityMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@IntensityMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IntensityMaster
				WHERE IntensityMasterID = @IntensityMasterID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IntensityMaster
			WHERE IntensityMasterID = @IntensityMasterID AND CompanyID=@CompanyID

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

