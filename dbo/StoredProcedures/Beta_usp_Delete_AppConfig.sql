

CREATE PROCEDURE [Beta_usp_Delete_AppConfig]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 09-26-2018
	-- Description	: Delete Condig for individual 
	--Parameters	: Exec [Usp_Delete_RoleMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@KeyID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM AppConfig WITH (NOLOCK)
				WHERE KeyID= @KeyID
				)
		BEGIN
			DELETE
			FROM AppConfig
			WHERE KeyID= @KeyID

			SET @ID = @KeyID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH;
END

GO

