



CREATE  PROCEDURE [dbo].[Usp_Cms_GetStateEmailTemplateNote]
--==============================================================
--Author		:	Nehal T
--Created Date	:	05-09-2025
--Description	:	Get Template Body
--Parameters	:	Exec [Usp_Cms_GetStateEmailTemplateNote] 
--					@templateId = 1
--============================================================== 
      @templateId INT = 0
AS
BEGIN
	BEGIN TRY ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		IF @templateId <> 0
		BEGIN 
					 SELECT [Body]
					 FROM [dbo].[Cms_CampaignEmailTemplates]
					 WHERE TemplateId = @templateId
		END 
        SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling		
	END CATCH;
END

GO

