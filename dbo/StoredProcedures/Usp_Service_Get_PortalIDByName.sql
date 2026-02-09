CREATE PROCEDURE [Usp_Service_Get_PortalIDByName]  
 -- =============================================  
 -- Author: Shailesh Desai  
 -- Create date : 11-May-2023  
 -- Description :  get PortalIDByName based on Email Subject  
 -- Parameters : Exec [Usp_Service_Get_PortalIDByName] @EmailSubject = 'Career'
 -- =============================================  
   
 /*  
 Change History  
 Sr,No       Name     Date    Changes   
 1)   Shailesh Desai       12 OCT 2023        Find Portal ID Based on Email Subject , Email Body and EmailFrom      
 =============================================  
 */  
--DECLARE  
  @EmailSubject VARCHAR(500)= NULL   
 ,@EmailBody VARCHAR(MAX)= NULL   
 ,@FromEmail VARCHAR(500)= NULL   
 ,@CompanyID TINYINT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  

  --INSERT INTO PortalIDbyNameString(EmailSubject ,EmailBody ,FromEmail ,CompanyID ) 
  --VALUES (@EmailSubject,@EmailBody,@FromEmail,@CompanyID)
								      
								   
  DECLARE @PortalID INT = 0;  	   
  DECLARE @Pname  varchar(255) = Convert(VarchaR(255),@EmailSubject) 
  
	SELECT @PortalID = PortalNameID 
		FROM BulkImportProfilePortalNameRules WITH(NOLOCK) WHERE ISActive  = 1
			AND PATINDEX('%'+EmailFrom+'%' , @FromEmail) > = 1 
			
	IF @PortalID is null OR @PortalID  = 0
	BEGIN
		SELECT @PortalID = PortalNameID 
		FROM BulkImportProfilePortalNameRules WITH(NOLOCK) WHERE ISActive  = 1
			AND PATINDEX('%'+[Subject]+'%' , @EmailSubject) > = 1
	END
	
	IF @PortalID is null OR @PortalID  = 0
	BEGIN
	SELECT @PortalID = PortalNameID 
		FROM BulkImportProfilePortalNameRules WITH(NOLOCK) WHERE ISActive  = 1
			AND PATINDEX('%'+EmailBody+'%' , @EmailBody) > = 1
	END

	IF @PortalID is null OR @PortalID  = 0
	BEGIN
		SET @PortalID = 38
	END


  --IF EXISTS (SELECT 1 FROM PortalNameMaster  WITH (NOLOCK) WHERE Lower(PortalNameText) = Lower(LTRIM(RTRIM(@Pname))) AND CompanyID = @CompanyID)  
  -- BEGIN  
  --  SET @PortalID = (SELECT PortalNameID FROM PortalNameMaster WITH(NOLOCK) WHERE Lower(PortalNameText) = Lower(LTRIM(RTRIM(@Pname))) AND CompanyID = @CompanyID)  
  -- END  
  --ELSE  
  -- BEGIN  
  --  INSERT INTO [dbo].PortalNameMaster (  
  --     PortalNameText   
  --     ,CompanyID       
  --     )  
  --  VALUES (  
  --   RTRIM(LTRIM(@Pname))  
  --   ,@CompanyID  
  --   )  
  
  --  SET @PortalID = IDENT_CURRENT('PortalNameMaster')  
  -- END  
     
  SELECT @PortalID as PortalNameID   ------------ 38 = Bulk Import Profiles  
     
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling    
 END CATCH;  
END

GO

