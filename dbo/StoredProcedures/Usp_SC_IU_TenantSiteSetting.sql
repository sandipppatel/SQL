
CREATE PROCEDURE [Usp_SC_IU_TenantSiteSetting]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 28-10-2021
-- Description:	IU Tenant Site Setting
-- =============================================
@TenantSiteSettingId AS INT = 0,
@TenantMasterId AS INT = 0,
@EnablePasscode AS BIT = 0,
@PasscodeText AS NVARCHAR(128) = NULL,
@EnableInstructionPanel AS BIT = 0,
@InstructionPanelText AS NVARCHAR(MAX) = NULL,
@JoinTheMovement AS NVARCHAR(MAX) = NULL,
@IsCaseSensitive AS BIT = 0,
@RequestEmailsForPasscode AS NVARCHAR(MAX) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		IF NOT EXISTS (SELECT TOP 1 TenantSiteSettingId FROM TenantSiteSetting WITH(NOLOCK) WHERE TenantSiteSettingId = @TenantSiteSettingId)
		BEGIN
			BEGIN TRANSACTION;
				INSERT INTO [dbo].[TenantSiteSetting]
					([TenantMasterId]
					,[EnablePasscode]
					,[PasscodeText]
					,[IsCaseSensitive]
					,[RequestEmailsForPasscode]
					,[EnableInstructionPanel]
					,[InstructionPanelText]
					,[JoinTheMovement])
				VALUES
					(@TenantMasterId
					,@EnablePasscode
					,@PasscodeText
					,@IsCaseSensitive
					,@RequestEmailsForPasscode
					,@EnableInstructionPanel
					,@InstructionPanelText
					,@JoinTheMovement)			
			COMMIT TRANSACTION;
		SET @TenantSiteSettingId = IDENT_CURRENT('TenantSiteSetting');
		END;
		ELSE
		BEGIN
			BEGIN TRANSACTION;
				UPDATE [dbo].[TenantSiteSetting]
				SET [TenantMasterId] = @TenantMasterId
				   ,[EnablePasscode] = @EnablePasscode
				   ,[PasscodeText] = @PasscodeText
				   ,[IsCaseSensitive] = @IsCaseSensitive
				   ,[RequestEmailsForPasscode] = @RequestEmailsForPasscode
				   ,[EnableInstructionPanel] = @EnableInstructionPanel
				   ,[InstructionPanelText] = @InstructionPanelText
				   ,[JoinTheMovement] = @JoinTheMovement
				WHERE TenantSiteSettingId = @TenantSiteSettingId
			COMMIT TRANSACTION;
		END;

		SELECT 	@TenantSiteSettingId;	
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

