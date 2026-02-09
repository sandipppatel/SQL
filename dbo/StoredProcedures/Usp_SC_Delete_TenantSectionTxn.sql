CREATE PROCEDURE [Usp_SC_Delete_TenantSectionTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 18-07-2021
-- EXEC Usp_Delete_TenantSectionTxn 0
-- =============================================
@TenantSectionTxnId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DELETE FROM TenantSectionTxn WHERE TenantSectionTxnId = @TenantSectionTxnId
		SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

