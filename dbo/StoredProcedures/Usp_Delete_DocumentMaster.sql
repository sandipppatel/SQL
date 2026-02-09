CREATE PROCEDURE [Usp_Delete_DocumentMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Delete DocumentMaster for individual 
	--Parameters	: Exec [Usp_Delete_DocumentMaster] 4567
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@DocumentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DocumentMaster WITH (NOLOCK)
				WHERE DocumentID = @DocumentID
				)
		BEGIN
			DELETE
			FROM DocumentMaster
			WHERE DocumentID = @DocumentID

			SET @ID = @DocumentID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

