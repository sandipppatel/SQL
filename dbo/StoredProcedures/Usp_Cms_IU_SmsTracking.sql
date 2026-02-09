

CREATE  PROCEDURE [dbo].[Usp_Cms_IU_SmsTracking]
-- =============================================
-- Author : Nehal T
-- Create date : 5/20/2025
-- Description : Insert Campaign SmsTracking
-- =============================================
	@SmsTracking Cms_CampaignSmsTrackingType READONLY		
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		BEGIN
			INSERT INTO [dbo].[Cms_CampaignSMSTracking]
				([CampaignId]
				,[AudienceId]
				,[EventType]
				,[EventTimestamp]
				,[MessageSid]
				,[Details])
				SELECT a.[CampaignId]
					,a.[AudienceId]
					,a.[EventType]
					,a.[EventTimestamp]
					,a.[MessageSid]
					,a.[Details]
				FROM @SmsTracking a

				SET @ID=IDENT_CURRENT('[dbo].[Cms_CampaignSMSTracking]')
		   END
		   SELECT @ID	
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

