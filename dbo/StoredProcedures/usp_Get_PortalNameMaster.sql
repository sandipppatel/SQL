CREATE PROCEDURE [usp_Get_PortalNameMaster]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 11-14-2016
	-- Description	: PortalNameMaster for individual PortalNameID
	--Parameters	: Exec [Usp_Get_PortalNameMaster] @PortalNameID=1
	-- =============================================
	@PortalNameID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT PortalNameID, PortalNameText
		FROM PortalNameMaster WITH (NOLOCK)
		WHERE PortalNameID = @PortalNameID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

