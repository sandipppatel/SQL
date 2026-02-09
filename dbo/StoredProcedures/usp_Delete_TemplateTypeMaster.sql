CREATE PROCEDURE [usp_Delete_TemplateTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-01-2016
-- Description	: Delete dbo.TemplateTypeMaster
-- Parameters	: Exec [usp_Delete_TemplateTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for TemplateTypeMaster table
	@TemplateTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TemplateTypeMaster WITH(NOLOCK)
				WHERE TemplateTypeID = @TemplateTypeID
				)
		BEGIN
			DELETE
			FROM TemplateTypeMaster
			WHERE TemplateTypeID = @TemplateTypeID

			SET @ID = @TemplateTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

