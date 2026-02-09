CREATE PROCEDURE [Usp_Delete_ZIPCodeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Delete ZIPCodeMaster for individual 
	--Parameters	: Exec [Usp_Delete_ZIPCodeMaster] 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@ZIPCodeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		--DECLARE @ID INT
		
		IF EXISTS (
				SELECT 1
				FROM ZIPCodeMaster WITH (NOLOCK)
				WHERE ZIPCodeID = @ZIPCodeID
				)
		BEGIN
			
			DELETE
			FROM ZIPCodeMaster
			WHERE ZIPCodeID = @ZIPCodeID

			--SET @ID = @ZIPCodeID
		END

		SELECT @ZIPCodeID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

