CREATE PROCEDURE [usp_Get_TemplateMaster_WithClientEmail]

-- =============================================
-- Author:		Haresh Kyada
-- Create date: 03/16/2022
-- Description: Get  template with replace email address dynamically 
-- Parameters	:	Exec [usp_Get_TemplateMaster_WithClientEmail]  4
-- =============================================
@TemplateID INT =0
,@FromEmailID INT=0	
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	
	DECLARE @FromEmail VARCHAR(255)=''
	IF(@FromEmailID=0)
		BEGIN
			SET @FromEmailID=22-- hr@rangam.com default
		END	
	SELECT @FromEmail=Email FROM FromEmailMaster WITH(NOLOCK) WHERE FromEmailID=@FromEmailID
	
	SELECT TemplateID
		,TemplateTitle
		,TemplateFile=REPLACE(TemplateFile,'#MailFrom#',lower(@FromEmail))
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

