
CREATE PROCEDURE [Usp_Get_TenantSiteSetting]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-10-2021
-- Description:	Get tenant site setting
-- =============================================
@TenantMasterId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT TOP 1 [TenantSiteSettingId]
			,[TenantMasterId]
			,[EnablePasscode]
			,[PasscodeText]
			,[IsCaseSensitive]
			,[RequestEmailsForPasscode]
			,[EnableInstructionPanel]
			,[InstructionPanelText]
			,[JoinTheMovement]
		FROM [dbo].[TenantSiteSetting] WITH(NOLOCK) 
			WHERE TenantMasterId = @TenantMasterId
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

