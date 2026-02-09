CREATE PROCEDURE [Usp_SC_IU_TenantMasterMenuTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-07-2021
-- Description: IU TenantMasterMenuTxn
-- =============================================
@TenantMasterId AS INT = 0
,@dtTable TT_SC_TenantMasterMenuTxnType READONLY

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			DELETE FROM TenantMasterMenuTxn WHERE TenantMasterId = @TenantMasterId; 
			INSERT INTO [dbo].[TenantMasterMenuTxn]
           ([ClientMenuId]
           ,[TenantMasterId]
		   ,[CustomMenuName]
		   ,[ForEmployee]		  
		   ,[ForGuest]
		   ,[RenderEmployeeMenu]
		   ,[RenderGuestMenu]
		   ,[TenantHeaderId]) SELECT * FROM @dtTable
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

