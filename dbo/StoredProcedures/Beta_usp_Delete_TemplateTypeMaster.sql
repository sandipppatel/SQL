


CREATE PROCEDURE [Beta_usp_Delete_TemplateTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.TemplateTypeMaster
	-- Parameters	: Exec [usp_Delete_TemplateTypeMaster] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for TemplateTypeMaster table
	@CompanyID tinyint=1
	,@TemplateTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM TemplateTypeMaster WITH(NOLOCK)
				WHERE TemplateTypeID = @TemplateTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM TemplateTypeMaster
			WHERE TemplateTypeID = @TemplateTypeID AND CompanyID=@CompanyID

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

