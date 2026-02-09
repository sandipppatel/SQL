

CREATE PROCEDURE [dbo].[Usp_Cms_IU_EmailTemplate]
-- =============================================
-- Author : Nehal T
-- Create date : 5/7/2025
-- Description : Insert Email Template
-- =============================================
	 @TemplateId INT=0
	,@TemplateName NVARCHAR(100)= NULL
	,@Subject NVARCHAR(255) = NULL
	,@Body NVARCHAR(MAX) = NULL
	,@CreatedBy NVARCHAR(100)= NULL
	,@CreatedAt DATETIME
	,@StateTemplateId INT
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@TemplateName<>'' and @TemplateName is not null)
		BEGIN
			IF (@TemplateId =0 or NOT EXISTS (SELECT 1 FROM [dbo].[Cms_CampaignEmailTemplates] WHERE TemplateId = @TemplateId))
			BEGIN
				INSERT INTO [dbo].[Cms_CampaignEmailTemplates] (
					TemplateName
					,[Subject]
					,[Body]
					,CreatedBy
					,CreatedAt
					,StateTemplateId
					)
				VALUES (
					RTRIM(LTRIM(@TemplateName))
					,RTRIM(LTRIM(@Subject))
					,@Body
					,@CreatedBy
					,GetDate()
					,@StateTemplateId
					)

				SET @ID = IDENT_CURRENT('[dbo].[Cms_CampaignEmailTemplates]')
			END
			ELSE
			BEGIN
				UPDATE [dbo].[Cms_CampaignEmailTemplates]
				SET TemplateName = RTRIM(LTRIM(@TemplateName))
					,[Subject] = RTRIM(LTRIM(@Subject))
					,[Body] = @Body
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

