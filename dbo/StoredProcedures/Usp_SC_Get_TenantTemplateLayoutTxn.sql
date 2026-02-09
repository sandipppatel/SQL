 
CREATE PROCEDURE [Usp_SC_Get_TenantTemplateLayoutTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 31-08-2021
-- EXEC Usp_Get_TenantTemplateLayoutTxn 1
-- =============================================
@TenantTemplateLayoutTxnId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	 SELECT TOP 1  
		 TTL.TenantTemplateLayoutTxnId,
		 TTL.TenantMasterId,
		 TTL.Layout,
		 TTL.Title,
		 TTL.IsActive
		FROM TenantTemplateLayoutTxn TTL WITH(NOLOCK) 		 
		WHERE TTL.TenantTemplateLayoutTxnId = @TenantTemplateLayoutTxnId 
	END TRY
	BEGIN CATCH
	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

