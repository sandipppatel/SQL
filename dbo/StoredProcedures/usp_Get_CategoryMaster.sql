CREATE PROCEDURE [usp_Get_CategoryMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: CategoryMaster for individual CategoryID
	--Parameters	: Exec [Usp_Get_CategoryMaster] @CategoryID=1
	-- =============================================
	@CategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CategoryID
			,CategoryName
		FROM CategoryMaster
		WHERE CategoryID = @CategoryID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

