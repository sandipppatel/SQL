CREATE PROCEDURE [Usp_SC_IU_TenantThemeDataTxn]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 08-07-2021
-- Description: IU TenantThemeDataTxn
-- =============================================
@TenantMasterId AS INT = 0
,@dtTable TT_SC_TenantThemeDataTxnType READONLY

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			DELETE FROM TenantThemeDataTxn WHERE TenantMasterId = @TenantMasterId; 
			
			INSERT INTO [dbo].[TenantThemeDataTxn]
           ([TenantMasterId]
           ,[KeyName]
           ,[Value]
		   ,[IsCustom])
		 SELECT * FROM @dtTable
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

