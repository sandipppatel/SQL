CREATE PROCEDURE [Beta_usp_Get_CategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: CategoryMaster for individual CategoryID
	--Parameters	: Exec [Usp_Get_CategoryMaster] @CategoryID=1
	-- =============================================
	@CompanyID tinyint=1
	,@CategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CategoryID
			,CategoryName
			,ClubID
		FROM CategoryMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 CategoryID = @CategoryID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

