CREATE PROCEDURE [usp_IU_TemplateTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Insert or update TemplateTypeMaster for individual 
	/*Parameters	: Exec [Usp_IU_TemplateTypeMaster] 1,N'Quick Text Template'
*/
	-- =============================================
	@TemplateTypeID INT = 0
	,@TemplateTypeText VARCHAR(25) = NULL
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
				INSERT INTO [dbo].TemplateTypeMaster (TemplateTypeText)
				VALUES (@TemplateTypeText)

				SET @ID = IDENT_CURRENT('TemplateTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].TemplateTypeMaster
				SET TemplateTypeText = @TemplateTypeText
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

