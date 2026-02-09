

CREATE PROCEDURE [Beta_usp_Delete_ReasonForStagesMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-08-2019
	-- Description	: Delete ReasonForStagesMaster for individual 
	--Parameters	: Exec Beta_usp_Delete_ReasonForStagesMaster 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ReasonForStagesMaster WITH (NOLOCK)
				WHERE ReasonID = @ReasonID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ReasonForStagesMaster
			WHERE ReasonID= @ReasonID AND CompanyID=@CompanyID

			SET @ID = @ReasonID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

