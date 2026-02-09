  
CREATE PROCEDURE[usp_SC_IU_VmsXmlTxn]  
-- =============================================  
-- Author: HARESH KYADA  
-- Create date : 03 NOV 2022  
-- Description : Insert XML job  
/*Parameters : Exec [usp_SC_IU_VmsXmlTxn]   
*/  
(  
@Xml VARCHAR(max)-- = ''  
,@ETag VARCHAR(50)=NULL,  
@FileName VARCHAR(50)=NULL,  
@ClientID INT=NULL,  
@JobDescription VARCHAR(MAX)=NULL,  
@JobTitle VARCHAR(200)=NULL,  
@IdValue VARCHAR(120) = NULL,  
@Zipcode VARCHAR(20) = NULL,  
@CityName VARCHAR(50) = NULL  
)  
AS  
BEGIN  
 BEGIN TRY  
    DECLARE @CompanyID INT=14
	 DECLARE @ParentCompanyID INT=1
	SELECT @ParentCompanyID=KeyValue from Appconfig WITH(NOLOCK) where keytext='RCI.ParentCompany'
	SELECT @CompanyID=KeyValue from Appconfig WITH(NOLOCK)  
			where keytext='RCI.Company.SourceAbled'
  IF @FileName IS NOT NULL  
   BEGIN  
    SELECT @ClientID=ClientID  
    FROM VMSClientNameTxn WITH(NOLOCK)   
    WHERE XmlNamePrefix IN(SELECT data from dbo.split(@FileName,'_') WHERE id=1)  
   END  
    
  IF @ClientID=0  
   BEGIN      
    SET @ClientID=NULL  
   END  
    
  DECLARE @ID INT=0  
  
  IF(@ETag IS NOT NULL)--import job from Amazon S3 Bucket if Exist with ETag than update else insert  
   BEGIN  
    IF EXISTS(select 1 from VmsXmlTxn WITH(NOLOCK) WHERE ETag=@ETag)  
     BEGIN  
      UPDATE VmsXmlTxn  
       SET XmlData=@Xml  
      WHERE ETag=@ETag  
      SELECT @ID=VmsXmlTxnID FROM VmsXmlTxn WITH(NOLOCK) WHERE ETag=@ETag   
     END  
    ELSE  
     BEGIN  
      INSERT INTO VmsXmlTxn(XmlData,CreatedDate,CityName,Zipcode,ClientID,JobDescription,JobTitle,ETag,FileName,CompanyID)   
      VALUES(@Xml,GETDATE(),@CityName,@Zipcode,@ClientID,@JobDescription,@JobTitle,@ETag,@FileName,@CompanyID)  
      SET @ID = IDENT_CURRENT('VmsXmlTxn')  
     END  
   END  
  ELSE  
   BEGIN  
    INSERT INTO VmsXmlTxn(XmlData,CreatedDate,CityName,Zipcode,ClientID,JobDescription,JobTitle,FileName,CompanyID)   
    VALUES(@Xml,GETDATE(),@CityName,@Zipcode,@ClientID,@JobDescription,@JobTitle,@FileName,@CompanyID)  
    SET @ID = IDENT_CURRENT('VmsXmlTxn')  
   END  
    
    
  IF @ID>0  
   BEGIN  
    DECLARE @Url VARCHAR(255)=NULL  
    SELECT @Url=keyvalue FROM  AppConfig WITH(NOLOCK) WHERE KeyText='IndicatorBox.Fieldglass.Scoreview' AND CompanyID=@ParentCompanyID AND ClientID IS NULL  
    IF LEN(@Url)>0  
     BEGIN  
      SET @Url=@Url+LTRIM(RTRIM(STR(@ID)))  
      UPDATE VmsXmlTxn SET ScoreUrl=@Url WHERE VmsXmlTxnID=@ID  
     END  
   END   
    
  SELECT @ID    
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

