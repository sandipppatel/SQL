

CREATE PROCEDURE [Beta_usp_Delete_ReasonForNotHiredMaster]
	-- =============================================
	-- Author		: Sweta
	-- Create date	: 19-8-2019
	-- Description	: Delete Reason for Not hired for individual 
	--Parameters	: Exec [Beta_usp_Delete_ReasonForNotHiredMaster] @ReasonForNotHiredID=1
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@ReasonForNotHiredID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM ReasonForNotHiredMaster
				WHERE ReasonForNotHiredID = @ReasonForNotHiredID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM ReasonForNotHiredMaster
			WHERE ReasonForNotHiredID = @ReasonForNotHiredID AND CompanyID=@CompanyID

			SET @ID = @ReasonForNotHiredID
		END
		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

