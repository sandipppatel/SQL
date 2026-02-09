CREATE PROCEDURE [Usp_Delete_TemplateMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Delete TemplateMaster for individual 
	--Parameters	: Exec [Usp_Delete_TemplateMaster]0 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@TemplateID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TemplateMaster WITH (NOLOCK)
				WHERE TemplateID = @TemplateID
				)
		BEGIN
			DELETE
			FROM TemplateMaster
			WHERE TemplateID = @TemplateID

			SET @ID = @TemplateID
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling

		SELECT 0
	END CATCH;
END

GO

