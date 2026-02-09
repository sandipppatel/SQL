

CREATE PROCEDURE [Beta_usp_Delete_CallScriptMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete CallScriptMaster for individual 
	--Parameters	: Exec [Usp_Delete_CallScriptMaster] 2
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@CallScriptID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CallScriptMaster
				WHERE CallScriptID = @CallScriptID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM CallScriptMaster
			WHERE CallScriptID = @CallScriptID AND CompanyID=@CompanyID

			SET @ID = @CallScriptID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

