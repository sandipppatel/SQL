

CREATE PROCEDURE [Beta_usp_Delete_TemplateMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete TemplateMaster for individual 
	--Parameters	: Exec [Usp_Delete_TemplateMaster]0 
	--return value :null(doesnot exist) and 0(FK REFERENCE constraint)
	-- =============================================
	@CompanyID tinyint=1
	,@TemplateID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TemplateMaster WITH (NOLOCK)
				WHERE TemplateID = @TemplateID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM TemplateMaster
			WHERE TemplateID = @TemplateID AND CompanyID=@CompanyID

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

