CREATE PROCEDURE [Beta_usp_API_Get_ClientKeyANDSecret_Verify_For_TokenGenerate]  
 -- =============================================  
 -- Author: Kruti Tur  
 -- Create date : 13/03/2024   
 -- exec Beta_usp_API_Get_ClientKeyANDSecret_Verify 'TLmlMeJKyJ6BM6T','Pj0kaDdklfFrONM'  
 -- =============================================  
@ClientKey VARCHAR(100)=NULL  
,@ClientSecret VARCHAR(100)=0  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;    
  SELECT     
   ClientKeyID  
   ,CK.CompanyID  
   ,ClientKey  
   ,ClientSecret  
   ,TokenKey  
   ,IsExpiresOn=CASE WHEN GETDATE()>ExpiresOn THEN 1 ELSE 0 END   
   ,IsTokenExpired = CASE WHEN TokenKey IS NULL THEN 1 ELSE  (CASE WHEN GETDATE() > ExpiresOn THEN 1 ELSE 0 END) END  
  
   FROM ClientApiKey CK WITH (NOLOCK)   
   LEFT JOIN TokenManagerTxn TM WITH (NOLOCK)   
   ON CK.CompanyID=TM.CompanyID  
   WHERE ClientKey=@ClientKey AND CK.ClientSecret=@ClientSecret   
 END TRY  
  
 BEGIN CATCH  
   EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

