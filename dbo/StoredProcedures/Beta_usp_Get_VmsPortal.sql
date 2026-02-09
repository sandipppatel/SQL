
CREATE PROCEDURE [Beta_usp_Get_VmsPortal]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 21-Aug-2020
	-- Description	: MSPMaster for individual ClientPortalID
	--Parameters	: Exec [Beta_usp_Get_VmsPortal] @@ClientPortalID = 1	
	-- =============================================
	@CompanyID tinyint=1,
	@ClientPortalID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT ClientPortalID,
		ClientPortalName 
		FROM ClientPortalMaster WITH (NOLOCK)
		WHERE ClientPortalID = @ClientPortalID
		AND CompanyID=@CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

