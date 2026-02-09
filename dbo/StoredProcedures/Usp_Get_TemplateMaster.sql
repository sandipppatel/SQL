-- =============================================
-- Author:		Haresh Kyada
-- Create date: 06-12-2015
-- Description: Get [Usp_Get_TemplateMaster]
-- Parameters	:	Exec [Usp_Get_TemplateMaster]  4
-- =============================================
CREATE PROCEDURE [Usp_Get_TemplateMaster]
	@TemplateID INT =0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	SELECT TemplateID
		,TemplateTitle
		,TemplateFile
		,IsTemplateActive
		,TemplateTypeID
		,ClientAccountTypeID FROM TemplateMaster WITH(NOLOCK) 
		WHERE TemplateID=@TemplateID
			

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

