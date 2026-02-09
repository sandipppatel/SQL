    
CREATE PROCEDURE [Beta_usp_Get_Contract_Approval_Notification_ToUser]     
/*    
Author  : HARESH KYADA    
Created On : 01/28/2019    
Description : Get Contract approval email to user Notification Details...............    
Parameters : EXEC  [dbo].[Beta_usp_Get_Contract_Approval_Notification_ToUser] 8695,1586,1,1    
*/    
@OfferAcceptedID INT = 0     
,@UserID INT=0    
,@ClientAccountTypeID INT=0    
,@CompanyID TINYINT=0      
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
    
  DECLARE @ParentCompanyID int=1  
  select @ParentCompanyID=keyvalue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.ParentCompany'   
  
  IF OBJECT_ID('tempdb..#Temp_Contract') IS NOT NULL    
   BEGIN    
    DROP TABLE #Temp_Contract    
   END    
    
  DECLARE @EMailBody VARCHAR(MAX)    
  DECLARE @html nvarchar(max)='', @table nvarchar(max)='',@row varchar(max);    
  DECLARE @EmailTo VARCHAR(1000)=NULL    
  DECLARE @EmailCC VARCHAR(500)=NULL    
  DECLARE @min INT,@Max INT    
  DECLARE @ContractTypeID INT    
    
  DECLARE @SiteUrl VARCHAR(500)    
    
  DECLARE @FromEmailID INT=0    
  DECLARE @Ext VARCHAR(5)=NULL    
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL    
  DECLARE @CurrentUserName VARCHAR(50)=''    
  DECLARE @LoginUserEmail VARCHAR(50)=''    
      
      
  SELECT     
   @Ext=Extension    
   ,@FromEmailID=FM.FromEmailID    
   ,@CurrentUserEmail=FM.Email    
   ,@CurrentUserName=UM.DisplayUserName     
   ,@LoginUserEmail=um.UserEmail       
  FROM UserMaster UM WITH(NOLOCK)    
  INNER JOIN UserCompanyTxn uct WITH(NOLOCK)    
   ON uct.UserID=um.UserID     
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)    
   ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1        
  WHERE UM.UserID=@UserID     
   AND uct.ClientAccountTypeID=@ClientAccountTypeID     
   AND UCT.CompanyID=@CompanyID    
      
  SELECT @EMailBody=ViewContent FROM ViewMaster WITH(NOLOCK)    
  WHERE CompanyID=@CompanyID AND ViewPath='/Views/MailTemplate/InternalContractApproval.cshtml'    
  SELECT @EmailCC=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='RCI.Common.HR'     
   AND CompanyID=@ParentCompanyID    
      
   
    
     
  SET @html ='<table cellspacing="2" cellpadding="4" style="border:none;">'    
      +N'<tbody>'    
      --+N'<tr>'    
      --+N'<th style="text-align:left;border: 1px solid #808080;">'    
      --+N'<span style="text-align:left;font-size: 12px; font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 18px">Contract Name</span></th>'          
      --+N'</tr>'    
  SET @row ='<tr style="border:none;"><td style="border:none;">'    
       +N'<span style="font-family: Arial, Helvetica, sans-serif; color: #606062; line-height: 28px">'    
       +N'<a style="font-family: Verdana, Geneva, sans-serif; font-size: 12px;cursor:pointer;text-decoration:none;" href="#DownloadLink#" target="_blank">#ContractName#</a>'    
       +N'</span></td>'    
       +N'</tr>'    
    
    
  SELECT @ContractTypeID=OAM.ContractTypeID FROM OfferAcceptedMaster OAM WITH(NOLOCK)    
  WHERE oam.OfferAcceptedID=@OfferAcceptedID AND OAM.CompanyID=@CompanyID    
     
  ;WITH subContract AS    
  (    
   SELECT 1 AS SubContractTypeID,'Employment Agreement' SubContractName,3 as LetterType UNION    
   SELECT 2 AS SubContractTypeID,'Corp To Corp' SubContractName,3 as LetterType UNION    
   SELECT 3 AS SubContractTypeID,'ExhibitA' SubContractName,3 as LetterType UNION    
   SELECT 4 AS SubContractTypeID,'Confirmation Letter' SubContractName,1 as LetterType UNION    
   SELECT 5 AS SubContractTypeID,'Purchase Order' SubContractName ,2 as LetterType UNION    
   SELECT 11 AS SubContractTypeID , 'Canada Employment Contract' SubContractName,3 as LetterType -- added by sweta May 16 for JNJ canada candidates    
     
  ) ,    
  ContractType as (    
  SELECT CASE WHEN SubContractTypeID=1 AND (@ContractTypeID IN(1,3,4,5)) THEN    
     'Employment Agreement'     
    WHEN SubContractTypeID=2  AND (@ContractTypeID in(2,3,5)) THEN    
     'Corp To Corp'    
    WHEN SubContractTypeID=3  AND (@ContractTypeID in(4,5)) THEN    
     'ExhibitA'    
    WHEN SubContractTypeID=4  AND (@ContractTypeID in(1,3,4,5)) THEN    
     'Confirmation Letter'    
    WHEN SubContractTypeID=5  AND (@ContractTypeID in(2,3,5)) THEN    
     'Purchase Order'    
    WHEN SubContractTypeID=11 AND (@ContractTypeID in(1,3,4,5)) THEN --added by sweta May 16 for JNJ canada candidates    
     'Canada Employment Contract'    
    
    END as ContractName    
    ,SubContractTypeID    
    ,@ContractTypeID  as ContractTypeID    
    ,@OfferAcceptedID as OfferAcceptedID    
    ,LetterType    
    ,ContractListBindID=CASE WHEN SubContractTypeID=3 THEN 4 ELSE SubContractTypeID END     
    FROM subContract    
   ), GenerateContract as    
    (SELECT    
    ROW_NUMBER() OVER(PARTITION BY SubContractTypeID ORDER BY OfferAcceptedContractTxnID DESC ) AS RowNumber    
    ,oTxn.OfferAcceptedContractTxnID    
    ,oTxn.OfferAcceptedID    
    ,oTxn.VendorID    
    ,oTxn.ContractTypeID    
    ,oTxn.SubContractTypeID    
    FROM OfferAcceptedContractTXN oTxn WITH(NOLOCK)        
    WHERE oTxn.OfferAcceptedID=@OfferAcceptedID AND CompanyID=@CompanyID    
    )    
      
   SELECT     
   ROW_NUMBER() OVER(ORDER BY OfferAcceptedContractTxnID DESC ) AS RowID    
   ,ct.ContractName    
   ,GC.OfferAcceptedContractTxnID    
   INTO #Temp_Contract    
   FROM ContractType ct    
   LEFT JOIN GenerateContract GC     
    ON GC.SubContractTypeID=ct.SubContractTypeID AND gc.RowNumber=1    
   WHERE OfferAcceptedContractTxnID IS NOT NULL    
   ORDER BY OfferAcceptedContractTxnID DESC    
      
       
  SELECT @min = MIN(RowID), @max = MAX(RowID)    
  FROM #Temp_Contract    
     
       
  SELECT @SiteUrl=KeyValue +'Acknowledge/DownloadOfferLetter?key=' FROM AppConfig WITH(NOLOCK) WHERE KeyText='SiteURL.Old' AND CompanyID=@ParentCompanyID    
      
  WHILE (@min <= @max)    
   BEGIN   
    
	
    SELECT @table = @table + Replace(
	REPLACE(@row,'#ContractName#',ISNULL(ContractName,''))
	,'#DownloadLink#'
	,           
     --@SiteUrl+dbo.UrlEncode([dbo].[Encrypt]('cID='+ LTRIM(RTRIM(STR(@CompanyID)))+'&cname='+ContractName+'&txnID=' +LTRIM(RTRIM(STR(OfferAcceptedContractTxnID))),'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))    
     --@SiteUrl+[dbo].[AESEncrypt]('cID='+ LTRIM(RTRIM(STR(@CompanyID)))+'&cname='+ContractName+'&txnID=' +LTRIM(RTRIM(STR(OfferAcceptedContractTxnID))))    
       @SiteUrl+dbo.UrlEncode([dbo].[AESEncrypt]('cID='+ LTRIM(RTRIM(STR(@CompanyID)))+'&cname='+ISNULL(ContractName,'')+'&txnID=' +LTRIM(RTRIM(STR(OfferAcceptedContractTxnID)))))    
     )    
     FROM #Temp_Contract WHERE RowID=@min    
    SET @min = @min + 1    
   END   
   print @table
  SET @html = @html + @table + CHAR(10) +     
    N'</tbody>'+        
    N'</table>';    
        
 SELECT @EMailBody=REPLACE(@EMailBody,'#TableString#',@html)
  
  SELECT @EMailBody=REPLACE(@EMailBody,'#UserName#',@CurrentUserName) 

  SELECT @EMailBody=REPLACE(@EMailBody,'#ExtNo#',ISNULL(@Ext,''))    
  SELECT @EMailBody=REPLACE(@EMailBody,'#UserEmail#',@CurrentUserEmail)    
      
	   

  DECLARE @SubjectLine VARCHAR(250)    
  DECLARE @ClientID INT=0      
      
  SELECT     
    @SubjectLine='Employment Contract - Rangam Consultants Inc.'    
    +'-'+ISNULL(CLIENT.ClientName,'')    
    +'-'+ISNULL(CM.FirstName,'') +' '+ ISNULL(CM.LastName,'')    
    +'-'+ISNULL(RM.RequirementCode,''),        
    @EmailTo=ISNULL(STUFF((    
      SELECT ';' + UM.UserEmail    
      FROM UserMaster UM WITH (NOLOCK)    
      WHERE um.UserID IN(RU.AccountManager,RU.ResourceCoordinator,ru.TeamLead,RU.SDMID)    
      FOR XML Path('')    
      ), 1, 1, ''),'')    
    ,@ClientID=RM.ClientID    
       FROM OfferAcceptedMaster oam WITH(NOLOCK)    
     INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)    
      on oTxn.OfferAcceptedID=oam.OfferAcceptedID    
     INNER JOIN MultipleSelection ms WITH(NOLOCK)    
      on ms.MultipleSelectionID=oTxn.MultipleSelectionID    
     INNER JOIN Selection ss WITH(NOLOCK)    
      on ss.SelectionID=ms.SelectionID    
     INNER JOIN CandidateMaster CM WITH(NOLOCK)    
      ON CM.CandidateID=SS.CandidateID    
     INNER JOIN RequirementMaster RM     
      ON RM.RequirementID=SS.RequirementID    
     INNER JOIN RequirementUserTxn RU WITH(NOLOCK)    
      ON RU.RequirementID=SS.RequirementID    
     INNER JOIN ClientMaster CLIENT  ON CLIENT.ClientID=RM.ClientID    
    WHERE oam.OfferAcceptedID=@OfferAcceptedID AND OAM.CompanyID=@CompanyID    
      
       
    
   IF @ClientID<>110    
    BEGIN    
     DECLARE @SecondaryPointOfContact varchar(500)       
     SET @SecondaryPointOfContact=ISNULL(STUFF((    
      SELECT ';' + um.useremail from [dbo].[ClientHoldingTxn] c with(nolock)    
      inner join usermaster um with(nolock) on um.userID=c.userID    
      where clientID=@ClientID and c.isactive=1 and IsPrimary=0    
      AND UM.isactive=1    
      FOR XML Path('')    
      ), 1, 1, ''),'')    
        
     IF LEN(@SecondaryPointOfContact)>0    
      BEGIN    
       SET @EmailCC=Concat(@EmailCC,';',@SecondaryPointOfContact)    
      END     
    
    END    
    
  --'Employment Contract - Rangam Consultants Inc. – Johnson & Johnson – Margret Verrinder - RCI-JSN-45346'     
  SELECT EmailTo=@EmailTo    
   ,EmailSubject=@SubjectLine    
   ,EmailBody=@EMailBody    
   ,BCCTo=NULL    
   ,CCTo=@EmailCC    
   ,EmailSentTypeID=4 --general EMail to user 'system generated' do not chage this sent type ID 4 to other ID     
   ,EmailForward=@CurrentUserEmail    
   ,FromEmailID=@FromEmailID    
      
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

