



CREATE PROCEDURE [dbo].[Usp_Cms_GetCampaignById]
--==============================================================
--Author		:	Nehal T
--Created Date	:	05-09-2025
--Description	:	Get Campaign By Campaign Id
--Parameters	:	Exec [Usp_Cms_GetCampaignById] 
--					@CampaignId = 1, @CampaignType = 'Email'
--============================================================== 
      @CampaignId INT = 0,
	  @CampaignType VARCHAR(10) = NULL
AS
BEGIN
	BEGIN TRY ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF @CampaignId <> 0
		BEGIN
			IF @CampaignType = 'Email'
			BEGIN
				SELECT A.CampaignId, CampaignName, CampaignType, SendMethod, ScheduledAt, A.CreatedBy, A.CreatedAt,
						C.TemplateName As EmailTemplateName,
						C.[Subject] As EmailTemplateSubject,
						C.[Body] As EmailTemplateBody,
						D.StateName As [EmailState]
				FROM [dbo].[Cms_Campaigns] A
					 LEFT JOIN [dbo].[Cms_Campaign_Templates_Map] B ON A.CampaignId = B.CampaignId
					 LEFT JOIN [dbo].[Cms_CampaignEmailTemplates] C ON B.EmailTemplateId = C.TemplateId
					 LEFT JOIN [dbo].[Cms_CampaignStateTemplates] D ON C.StateTemplateId = D.StateTemplateId
				WHERE A.CampaignId = @CampaignId
			END
			ELSE --For SMS
			BEGIN
				SELECT A.CampaignId, CampaignName, CampaignType, SendMethod, ScheduledAt, A.CreatedBy, A.CreatedAt,
						E.TemplateName As SmsTemplateName,
						E.[Message] As SmsBody,
						F.[StateName] As [SmsState]
					 FROM [dbo].[Cms_Campaigns] A
					 LEFT JOIN [dbo].[Cms_Campaign_Templates_Map] B ON A.CampaignId = B.CampaignId
					 LEFT JOIN [dbo].[Cms_CampaignSMSTemplates] E ON B.SMSTemplateId = E.TemplateId
					 LEFT JOIN [dbo].[Cms_CampaignStateTemplates] F ON E.StateTemplateId = F.StateTemplateId
					 WHERE A.CampaignId = @CampaignId
			END
		END 
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling		
	END CATCH;
END

GO

