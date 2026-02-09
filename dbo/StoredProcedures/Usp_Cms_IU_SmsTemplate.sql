

CREATE PROCEDURE [dbo].[Usp_Cms_IU_SmsTemplate]
-- =============================================
-- Author : Nehal T
-- Create date : 5/9/2025
-- Description : Insert Sms Template
-- =============================================
	 @TemplateId INT=0
	,@StateTemplateId INT
	,@TemplateName NVARCHAR(100)= NULL
	,@Message NVARCHAR(500) = NULL
	,@CreatedBy NVARCHAR(100)= NULL
	,@CreatedAt DATETIME
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@TemplateName<>'' and @TemplateName is not null)
		BEGIN
			IF (@TemplateId =0 or NOT EXISTS (SELECT 1 FROM Cms_CampaignSMSTemplates WHERE TemplateId = @TemplateId))
			BEGIN
				INSERT INTO [dbo].[Cms_CampaignSMSTemplates] (
					TemplateName
					,[Message]
					,CreatedBy
					,CreatedAt
					,StateTemplateId
					)
				VALUES (
					RTRIM(LTRIM(@TemplateName))
					,RTRIM(LTRIM(@Message))
					,@CreatedBy
					,GetDate()
					,@StateTemplateId
					)

				SET @ID = IDENT_CURRENT('[dbo].[Cms_CampaignSMSTemplates]')
			END
			ELSE
			BEGIN
				UPDATE [dbo].[Cms_CampaignSMSTemplates]
				SET TemplateName = RTRIM(LTRIM(@TemplateName))
					,[Message] = RTRIM(LTRIM(@Message))
					,CreatedBy = RTRIM(LTRIM(@CreatedBy))
					,StateTemplateId = @StateTemplateId
				WHERE TemplateId = @TemplateId

				SET @ID = @TemplateId
			END
		END
		SELECT @ID

	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

