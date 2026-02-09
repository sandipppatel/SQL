

CREATE PROCEDURE [Beta_usp_IU_TemplateMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update TemplateMaster for individual 
	/*Parameters	: Exec [Usp_IU_TemplateMaster] 
*/
	-- =============================================
	@TemplateID INT = 0
	,@TemplateTitle VARCHAR(100) = NULL
	,@TemplateFile VARCHAR(max) = NULL
	,@IsTemplateActive BIT = 0
	,@TemplateTypeID INT = 0
	,@ClientAccountTypeID INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@TemplateTitle <> ''
				AND @TemplateTitle IS NOT NULL
				AND @TemplateFile <> ''
				AND @TemplateFile IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM TemplateTypeMaster WITH (NOLOCK)
						WHERE TemplateTypeID = @TemplateTypeID
						)
				AND EXISTS (
						SELECT 1
						FROM ClientAccountType WITH (NOLOCK)
						WHERE ClientAccountTypeID = @ClientAccountTypeID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM TemplateMaster WITH (NOLOCK)
						WHERE TemplateID = @TemplateID
						)
					)
				BEGIN
					INSERT INTO [dbo].TemplateMaster (
						TemplateTitle
						,TemplateFile
						,IsTemplateActive
						,TemplateTypeID
						,ClientAccountTypeID
						,CompanyID
						)
					VALUES (
						@TemplateTitle
						,@TemplateFile
						,@IsTemplateActive
						,@TemplateTypeID
						,@ClientAccountTypeID
						,@CompanyID
						)

					SET @ID = IDENT_CURRENT('TemplateMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].TemplateMaster
					SET TemplateTitle = @TemplateTitle
						,TemplateFile = @TemplateFile
						,IsTemplateActive = @IsTemplateActive
						,TemplateTypeID = @TemplateTypeID
						,ClientAccountTypeID = @ClientAccountTypeID
						,CompanyID=@CompanyID
					WHERE TemplateID = @TemplateID

					SET @ID = @TemplateID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

