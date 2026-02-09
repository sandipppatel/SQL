

CREATE  PROCEDURE [dbo].[Usp_Cms_IU_EmailTracking]
-- =============================================
-- Author : Nehal T
-- Create date : 5/20/2025
-- Description : Insert Campaign Email Tracking
-- =============================================
	@EmailTracking Cms_CampaignEmailTrackingType READONLY		
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		BEGIN
			INSERT INTO [dbo].[Cms_CampaignEmailTracking]
				([CampaignId]
				,[AudienceId]
				,[EventType]
				,[EventTimestamp]
				,[MessageId]
				,[Details])
				SELECT a.[CampaignId]
					,a.[AudienceId]
					,a.[EventType]
					,a.[EventTimestamp]
					,a.[MessageSid]
					,a.[Details]
				FROM @EmailTracking a

				SET @ID=IDENT_CURRENT('[dbo].[Cms_CampaignEmailTracking]')
		   END
		   SELECT @ID	
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

