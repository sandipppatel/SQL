CREATE PROCEDURE [Beta_usp_Get_PriorityCategoryMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: PriorityCategoryMaster for individual CategoryID
	-- =============================================
	@CompanyID tinyint=1
	,@PriorityCategoryID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PriorityCategoryID
			,PriorityCategoryName			
		FROM PriorityCategoryMaster WITH(NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 PriorityCategoryID = @PriorityCategoryID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

