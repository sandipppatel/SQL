

CREATE PROCEDURE [dbo].[Usp_Cms_IU_CampaignsAudienceMap]
-- =============================================
-- Author : Nehal T
-- Create date : 5/7/2025
-- Description : Insert [dbo].[Cms_Campaign_Audience_Map]
-- =============================================
	@Id INT=0
	,@CampaignId INT=0
	,@AudienceId INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @IDn INT
		IF(@CampaignId<>0 and @AudienceId <>0)
		BEGIN
			IF ((@CampaignId =0 and @AudienceId =0) or NOT EXISTS (SELECT 1 FROM [dbo].[Cms_Campaign_Audience_Map] WHERE CampaignId = @CampaignId and AudienceId = @AudienceId))
			BEGIN
				INSERT INTO [dbo].[Cms_Campaign_Audience_Map] (
					CampaignId
					,AudienceId
					)
				VALUES (
					@CampaignId, 
					@AudienceId
					)

				SET @IDn = IDENT_CURRENT('[dbo].[Cms_Campaign_Audience_Map]')
			END
		END
		SELECT @IDn

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

