-- =============================================
-- Author:		Suchit Khunt
-- Create date: 19-11-2021
-- Description:	Get tenant layout details
-- =============================================
CREATE PROCEDURE [Usp_SC_Get_TenantLayout]
@TenantMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			TL.TenantLayoutId,
			TL.TenantMasterId,
			TL.HeaderLayoutGridName,
			TL.FooterLayoutGridName,
			TL.HeaderContent,
			TL.HeaderNavCss,
			TL.HeaderNavLightCss,
			TL.HeaderNavDarkCss,
			TL.FooterContent,
			TL.FooterCss,
			TL.FooterLightCss,
			TL.FooterDarkCss
		FROM TenantLayout TL WITH(NOLOCK)
			WHERE TL.TenantMasterId = @TenantMasterId
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

