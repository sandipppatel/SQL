

CREATE PROCEDURE [Beta_usp_IU_TemplateTypeMaster]
	-- =============================================
	-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update TemplateTypeMaster for individual 
	/*Parameters	: Exec [Usp_IU_TemplateTypeMaster] 1,N'Quick Text Template'
*/
	-- =============================================
	@TemplateTypeID INT = 0
	,@TemplateTypeText VARCHAR(25) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@TemplateTypeText <> ''
				AND @TemplateTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM TemplateTypeMaster WITH (NOLOCK)
						WHERE TemplateTypeID = @TemplateTypeID
						)
					)
				BEGIN
					INSERT INTO [dbo].TemplateTypeMaster (TemplateTypeText,CompanyID)
					VALUES (@TemplateTypeText,@CompanyID)

					SET @ID = IDENT_CURRENT('TemplateTypeMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].TemplateTypeMaster
						SET TemplateTypeText = @TemplateTypeText
							,CompanyID=@CompanyID
					WHERE TemplateTypeID = @TemplateTypeID

					SET @ID = @TemplateTypeID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

