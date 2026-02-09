CREATE PROCEDURE [usp_Get_TemplateTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-01-2016
-- Description	: Get Single Record of dbo.TemplateTypeMaster
-- Parameters	: Exec [usp_Get_TemplateTypeMaster]  1
-- =============================================
 -- Parameters for TemplateTypeMaster table
 @TemplateTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				TemplateTypeID, 
  				TemplateTypeText
  		FROM dbo.TemplateTypeMaster WITH(NOLOCK)
  		WHERE TemplateTypeID= @TemplateTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

