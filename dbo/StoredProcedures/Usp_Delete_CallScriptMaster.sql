CREATE PROCEDURE [Usp_Delete_CallScriptMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Delete CallScriptMaster for individual 
	--Parameters	: Exec [Usp_Delete_CallScriptMaster] 2
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CallScriptID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CallScriptMaster
				WHERE CallScriptID = @CallScriptID
				)
		BEGIN
			DELETE
			FROM CallScriptMaster
			WHERE CallScriptID = @CallScriptID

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

