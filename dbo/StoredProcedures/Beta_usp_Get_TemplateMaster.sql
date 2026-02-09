

-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description: Get [Usp_Get_TemplateMaster]
	-- Parameters	:	Exec [Usp_Get_TemplateMaster]  4
-- =============================================
CREATE PROCEDURE [Beta_usp_Get_TemplateMaster]
	@CompanyID tinyint=1
	,@TemplateID INT =0		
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
		WHERE CompanyID=@CompanyID
			AND	 TemplateID=@TemplateID
			

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

