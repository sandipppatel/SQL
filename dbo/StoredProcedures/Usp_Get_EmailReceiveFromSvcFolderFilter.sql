CREATE PROCEDURE [Usp_Get_EmailReceiveFromSvcFolderFilter]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: EmailReceiveFromSvcFolderFilter for individual FolderFilterID
	--Parameters	: Exec [Usp_Get_EmailReceiveFromSvcFolderFilter] @FolderFilterID=1
	-- =============================================
	@FolderFilterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT FolderFilterID
			,FolderFilterText
			,EmailFolderID
		FROM EmailReceiveFromSvcFolderFilter WITH (NOLOCK)
		WHERE FolderFilterID = @FolderFilterID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

