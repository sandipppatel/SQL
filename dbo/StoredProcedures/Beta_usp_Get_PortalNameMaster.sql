

CREATE PROCEDURE [Beta_usp_Get_PortalNameMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: PortalNameMaster for individual PortalNameID
	--Parameters	: Exec [Usp_Get_PortalNameMaster] @PortalNameID=1
	-- =============================================
	@CompanyID tinyint=1
	,@PortalNameID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT PortalNameID, PortalNameText
		FROM PortalNameMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 PortalNameID = @PortalNameID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

