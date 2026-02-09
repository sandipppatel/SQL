


CREATE PROCEDURE [Beta_usp_Delete_ReasonForTerminationMaster]
	-- =============================================
	-- Author		: Sweta
	-- Create date	: 16-8-2019
	-- Description	: Delete Reason for termination for individual 
	--Parameters	: Exec [Beta_usp_Delete_ReasonForTerminationMaster] @ReasonForTerminationID=1
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForTerminationID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ReasonForTerminationMaster
				WHERE ReasonForTerminationID = @ReasonForTerminationID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ReasonForTerminationMaster
			WHERE ReasonForTerminationID = @ReasonForTerminationID AND CompanyID=@CompanyID

			SET @ID = @ReasonForTerminationID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

