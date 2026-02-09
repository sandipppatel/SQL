

CREATE PROCEDURE [Beta_usp_Delete_ReasonForDeclinationMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-8-2019
	-- Description	: Delete ReasonForDeclinationMaster for individual 
	--Parameters	: Exec [Beta_usp_Delete_ReasonForDeclinationMaster] @ReasonForDeclinationID=1
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForDeclinationID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ReasonForDeclinationMaster
				WHERE ReasonForDeclinationID = @ReasonForDeclinationID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ReasonForDeclinationMaster
			WHERE ReasonForDeclinationID = @ReasonForDeclinationID AND CompanyID=@CompanyID

			SET @ID = @ReasonForDeclinationID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

