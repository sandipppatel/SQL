CREATE PROCEDURE [Usp_Delete_EmailReceiveFromSvcFolderFilter]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: Delete EmailReceiveFromSvcFolderFilter for individual 
	--Parameters	: Exec [Usp_Delete_EmailReceiveFromSvcFolderFilter] 0
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@FolderFilterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM EmailReceiveFromSvcFolderFilter WITH (NOLOCK)
				WHERE FolderFilterID = @FolderFilterID
				)
		BEGIN
			DELETE
			FROM EmailReceiveFromSvcFolderFilter
			WHERE FolderFilterID = @FolderFilterID

			SET @ID = @FolderFilterID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

