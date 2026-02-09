CREATE PROCEDURE [usp_AI_Get_ID_PortalNameMaster]
	-- =============================================
	-- Author		: Anugrah Shrivastava
	-- Create date	: 13-02-2023
	-- Description	: Fetch PortalNameID from PortalNameMaster for the given portal name
	--Parameters	: Exec [usp_AI_Get_ID_PortalNameMaster] @PortalNameText='Monster', 
	-- =============================================
	@PortalNameText VARCHAR(50) = 'Others'
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
	        IF (EXISTS(SELECT 1 FROM PortalNameMaster WITH (NOLOCK) WHERE PortalNameText = @PortalNameText))
	        	BEGIN
	        		SELECT PortalNameID FROM PortalNameMaster WITH (NOLOCK) WHERE PortalNameText = @PortalNameText
	        	END
	        ELSE
	        	BEGIN
	        		SELECT TOP 1 PortalNameID FROM  PortalNameMaster WITH (NOLOCK)
	        	END
	        END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

