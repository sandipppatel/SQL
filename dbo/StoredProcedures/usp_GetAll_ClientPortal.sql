
CREATE PROCEDURE [usp_GetAll_ClientPortal]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 27-May-2019
	-- Description	: Client Portal
	--Parameters	: Exec [usp_GetAll_ClientPortal] 
	-- =============================================
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		SELECT ClientPortalID
				,ClientPortalName
		FROM ClientPortalMaster WITH(NOLOCK)
		WHERE CompanyID = 1

		OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

