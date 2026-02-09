CREATE PROCEDURE [Usp_ClientPortal_OneClickTenant_Remove]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2023-11-23
-- Description:	One Click Portal Deletion
-- EXEC Usp_ClientPortal_OneClickTenant_Remove 10
-- =============================================
@RemoveTenantMasterId AS INT
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;

		
		DELETE FROM TenantSeoManager WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantThemeDataTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantTemplateTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantTemplateLayoutTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantSectionTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantMasterMenuTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantDetailTypeTxn WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantSiteSetting WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantLayout WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantFooter WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantHeader WHERE TenantMasterId = @RemoveTenantMasterId;
		DELETE FROM TenantMaster WHERE TenantMasterId = @RemoveTenantMasterId; 
		   
		COMMIT TRANSACTION;

		SELECT @RemoveTenantMasterId AS ID;
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

