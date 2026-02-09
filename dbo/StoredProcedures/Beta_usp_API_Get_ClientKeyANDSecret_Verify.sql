CREATE PROCEDURE [Beta_usp_API_Get_ClientKeyANDSecret_Verify]  
 -- =============================================  
 -- Author: Kruti Tur  
 -- Create date : 13/03/2024   
 -- exec Beta_usp_API_Get_ClientKeyANDSecret_Verify 'TLmlMeJKyJ6BM6T','Pj0kaDdklfFrONM','%2bCHwiZwHQ5gRm6s%2f7QH9p6xuzyc0iV9TCjsbDIfRDrYo%2f7TxSi2uClUY7TzChdagl0KDAmXYaoIrDvVxXDoLSg715oKZITLQmqrnj1qrYDqW3%2f7Yi3ne1vH4danLRtAjXwCHlCFcyXGyKoHCE6ucc57g1YW1ShMIf26N%2fzhQLHI7VlfZk38kKhnjng1c9zB2'  
 -- =============================================  
@ClientKey VARCHAR(100)=NULL  
,@ClientSecret VARCHAR(100)=0  
,@Token NVARCHAR(1000)=NULL   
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
   ,ExpiresOn  
   ,GETDATE() as Currdate  
   ,IsExpiresOn=CASE WHEN GETDATE()>ExpiresOn THEN 1 ELSE 0 END   
   ,IsTokenExpired=CASE WHEN GETDATE() > ExpiresOn THEN 1 ELSE 0 END   
  
   FROM ClientApiKey CK WITH (NOLOCK)   
   LEFT JOIN TokenManagerTxn TM WITH (NOLOCK)   
   ON CK.CompanyID=TM.CompanyID  
   WHERE ClientKey=@ClientKey AND CK.ClientSecret=@ClientSecret AND TM.TokenKey = @Token  
 END TRY  
  
 BEGIN CATCH  
   EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

