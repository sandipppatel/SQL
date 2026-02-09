
CREATE PROCEDURE [Usp_SC_Delete_TenantDetailTypeTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-07-2021
-- Description:	Delete TenantDetailTypeTxn
-- =============================================
@TenantDetailTypeTxnId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DELETE FROM TenantDetailTypeTxn WHERE TenantDetailTypeTxnId = @TenantDetailTypeTxnId
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

