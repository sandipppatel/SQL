  
CREATE PROCEDURE[usp_SC_U_VmsXmlTxn]  
-- =============================================  
-- Author  : HARESH KYADA  
-- Create date : 11 NOV 2022  
-- Description : update score   
--
/*Parameters : Exec [usp_SC_U_VmsXmlTxn]   
*/  
(  
@VmsXmlTxnID INT=0  
,@JAI DECIMAL(9,2)=NULL  
,@LAI DECIMAL(9,2)=NULL  
,@RequirementID INT=0  
)  
AS  
BEGIN  
 BEGIN TRY  
	DECLARE @CompanyID INT=14
	DECLARE @ParentCompanyID INT=1
	SELECT @ParentCompanyID=KeyValue from Appconfig WITH(NOLOCK) where keytext='RCI.ParentCompany'
	SELECT @CompanyID=KeyValue from Appconfig WITH(NOLOCK)  
			where keytext='RCI.Company.SourceAbled'

  UPDATE VmsXmlTxn  
           SET JAI=@JAI  
     ,LAI=@LAI  
  WHERE VmsXmlTxnID=@VmsXmlTxnID  
    
  IF(@RequirementID>0)  
   BEGIN  
    IF EXISTS(select 1 FROM VmsXmlTxnRequirementTxn WITH(NOLOCK)   
     WHERE VmsXmlTxnID=@VmsXmlTxnID AND RequirementID=@RequirementID)  
     BEGIN  
      DECLARE @Url VARCHAR(255)=NULL  
      SELECT @Url=keyvalue FROM  AppConfig WITH(NOLOCK) WHERE KeyText='IndicatorBox.Fieldglass.Scoreview' AND CompanyID=@ParentCompanyID AND ClientID IS NULL  
      IF LEN(@Url)>0  
       BEGIN  
        SET @Url=@Url+LTRIM(RTRIM(STR(@RequirementID)))  
          
       END  
      UPDATE VmsXmlTxnRequirementTxn   
       SET JAI=@JAI  
       ,LAI=@LAI  
       ,ScoreUrl=@Url  
      WHERE VmsXmlTxnID=@VmsXmlTxnID AND RequirementID=@RequirementID  
     END  
   END  
  
  SELECT ScoreUrl FROM  VmsXmlTxn WITH(NOLOCK) WHERE VmsXmlTxnID=@VmsXmlTxnID  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

