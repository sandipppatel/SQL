

CREATE PROCEDURE [dbo].[Usp_Cms_IU_CampaignsTemplatesMap]
-- =============================================
-- Author : Nehal T
-- Create date : 5/7/2025
-- Description : Insert [dbo].[Usp_Cms_IU_CampaignsTemplatesMap]
-- =============================================
	@Id INT=0
	,@CampaignId INT=0
	,@EmailTemplateId INT = NULL
	,@SmsTemplateId INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @IDn INT
		IF(@CampaignId<>0)
		BEGIN
			IF (@CampaignId =0 or NOT EXISTS (SELECT 1 FROM [dbo].[Cms_Campaign_Templates_Map] WHERE CampaignId = @CampaignId))
			BEGIN
				INSERT INTO [dbo].[Cms_Campaign_Templates_Map] (
					CampaignId
					,EmailTemplateId
					,SMSTemplateId
					)
				VALUES (
					@CampaignId, @EmailTemplateId, @SmsTemplateId
					)

				SET @IDn = IDENT_CURRENT('[dbo].[Cms_Campaign_Templates_Map]')
			END
		END
		SELECT @IDn

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

