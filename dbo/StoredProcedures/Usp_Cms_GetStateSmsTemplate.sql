



CREATE  PROCEDURE [dbo].[Usp_Cms_GetStateSmsTemplate]
--==============================================================
--Author		:	Nehal T
--Created Date	:	05-09-2025
--Description	:	Get All Sms Template for campaign based on state 
--Parameters	:	Exec [Usp_Cms_GetStateSmsTemplate] 
--					@StateTemplateId = 29
--============================================================== 
      @StateTemplateId INT = 0
AS
BEGIN
	BEGIN TRY ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF @StateTemplateId <> 0
		BEGIN 
					 SELECT TemplateId, TemplateName
					 FROM [dbo].[Cms_CampaignSMSTemplates]
					 WHERE StateTemplateId = @StateTemplateId
		END 
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling		
	END CATCH;
END

GO

