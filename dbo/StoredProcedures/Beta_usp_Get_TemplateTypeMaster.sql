


CREATE PROCEDURE [Beta_usp_Get_TemplateTypeMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.TemplateTypeMaster
	-- Parameters	: Exec [usp_Get_TemplateTypeMaster]  1
-- =============================================
 -- Parameters for TemplateTypeMaster table
	@CompanyID tinyint=1
	,@TemplateTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				TemplateTypeID, 
  				TemplateTypeText
  		FROM dbo.TemplateTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	TemplateTypeID= @TemplateTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

