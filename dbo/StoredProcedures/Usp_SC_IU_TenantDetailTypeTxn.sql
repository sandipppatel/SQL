 
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Usp_SC_IU_TenantDetailTypeTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-07-2021
-- Description: IU TenantMasterMenuTxn
-- =============================================
@TenantMasterId AS INT = 0,
@dtTable TT_SC_TenantDetailTypeTxnType READONLY

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION; 		
			DELETE FROM TenantDetailTypeTxn WHERE TenantDetailTypeTxnId IN(SELECT TDTT.TenantDetailTypeTxnId FROM TenantDetailTypeTxn TDTT WITH(NOLOCK)
				INNER JOIN TenantDetailType  TDT WITH(NOLOCK) ON TDTT.TenantDetailTypeId = TDT.TenantDetailTypeId
				WHERE TenantControlTypeId != 3 AND TenantMasterId = @TenantMasterId)
			INSERT INTO [dbo].[TenantDetailTypeTxn]
				([TenantMasterId]
				,[TenantDetailTypeId]
				,[Value]
				,[ChildValue]) SELECT * FROM @dtTable
		COMMIT TRANSACTION;
	SELECT 1;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	SELECT 0;
	END CATCH;
SET NOCOUNT OFF;
END

GO

