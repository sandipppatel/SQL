 
CREATE PROCEDURE [Usp_SC_GetAll_TenantTemplateLayoutTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-08-2021
-- EXEC Usp_GetAll_TenantTemplateLayoutTxn 1
-- =============================================
@TenantMasterId AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	 
	SELECT  
		 TTL.TenantTemplateLayoutTxnId,
		 TTL.TenantMasterId,
		 TTL.Layout,
		 TTL.Title,
		 TTL.IsActive
		FROM TenantTemplateLayoutTxn TTL WITH(NOLOCK) 		 
		WHERE TTL.TenantMasterId = @TenantMasterId
		ORDER BY TTL.TenantTemplateLayoutTxnId DESC
	 
	END TRY
	BEGIN CATCH
	   
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

