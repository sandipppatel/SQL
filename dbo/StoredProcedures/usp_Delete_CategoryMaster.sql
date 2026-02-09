CREATE PROCEDURE [usp_Delete_CategoryMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: Delete CategoryMaster for individual 
	--Parameters	: Exec [Usp_Delete_CategoryMaster] @CategoryID=678
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM CategoryMaster
				WHERE CategoryID = @CategoryID
				)
		BEGIN
			DELETE
			FROM CategoryMaster
			WHERE CategoryID = @CategoryID

			SET @ID = @CategoryID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

