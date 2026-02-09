  
CREATE PROCEDURE [Beta_usp_Get_InterviewTemplate_Notification_ToCandidate]   
/*  
Author  : HARESH KYADA  
Created On : 24/05/2021  
EXEC Beta_usp_Get_InterviewTemplate_Notification_ToCandidate  4,11051,5420,1081,1,1  
*/  
/*          
----------------------------------------------------------------------------------------------------          
Update History :-          
----------------------------------------------------------------------------------------------------          
SrNo.     UpdatedDate     UpdatedBy           Description          
1.        03 April 2025    Srishti Gaur        Replace Carrer URL to TA     
*/  
@ClientInterviewTemplateID INT=0  
,@InterviewID INT=0  
,@InterviewDetailID INT=0  
,@UserID INT=0  
,@ClientAccountTypeID INT=0  
,@CompanyID TINYINT=0   
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
    
  --=====CHECK CHECK CRA FROM OLD SOURCE PROS OR NEW   
  DECLARE @CRAFromPage VARCHAR(5)  
  SELECT @CRAFromPage=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='CRA.FromPage'  
      
  
  DECLARE @SiteUrl VARCHAR(500)=NULL  
  DECLARE @ActionName VARCHAR(50)='Survey/question?sp=';  
  
    
  DECLARE @EmailBody VARCHAR(max)=NULL  
  DECLARE @EmailSubject VARCHAR(200)=NULL  
  DECLARE @FromEmailID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @UserCellNo VARCHAR(20)=NULL  
  DECLARE @InteviewDetailsID INT=NULL  
  DECLARE @UserWorkPhone VARCHAR(20)=NULL  
    
  IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL  
   BEGIN  
    DROP TABLE #UserTemp;  
            END;  
  
  CREATE TABLE #UserTemp  
  (     
   Extension VARCHAR(5),  
   FromEmailID INT,  
   CurrentUserEmail VARCHAR(255),  
   CurrentUserName VARCHAR(50),  
   LoginUserEmail VARCHAR(50),  
   UserCellNo VARCHAR(20),  
   UserWorkPhone VARCHAR(20),  
  )  
     
  INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID   
  SELECT   
   @Ext=Extension  
   ,@FromEmailID=FromEmailID  
   ,@CurrentUserEmail=CurrentUserEmail  
   ,@CurrentUserName=CurrentUserName   
   ,@LoginUserEmail=LoginUserEmail  
   ,@UserCellNo=UserCellNo  
   ,@UserWorkPhone=UserWorkPhone  
   FROM #UserTemp  
      
  DECLARE @SelectionID int=0   
  DECLARE @CandidateName VARCHAR(150)=NULL  
  DECLARE @CandidateEmail VARCHAR(255)=NULL  
  DECLARE @RequirementCode VARCHAR(50)=NULL  
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL  
  DECLARE @RequirementJobType VARCHAR(150)=NULL  
  DECLARE @RequirementContractType VARCHAR(150)=NULL  
  DECLARE @RequirementDuration VARCHAR(100)=NULL  
  DECLARE @RequirementJobDesc VARCHAR(MAX)=NULL  
  
  DECLARE @RDCreatedDate VARCHAR(12)=NULL  
  DECLARE @RequirementOpenDate VARCHAR(12)=NULL  
  DECLARE @RequirementAddress VARCHAR(150)=NULL    
  DECLARE @RequirementClient VARCHAR(250)=NULL  
  DECLARE @ClientName VARCHAR(250)=NULL  
  DECLARE @TLMEmail VARCHAR(255)=NULL  
  DECLARE @AMEmail VARCHAR(255)=NULL  
  DECLARE @AMPhone VARCHAR(150)=NULL  
  DECLARE @AMName VARCHAR(250)=NULL  
  DECLARE @AMExt VARCHAR(250)=NULL  
  DECLARE @AMLinkedInProfile VARCHAR(500)=NULL  
  DECLARE @TREmail VARCHAR(255)=NULL  
  
  
  DECLARE @InterviewDateTime VARCHAR(25)=NULL  
  DECLARE @IntDateTime DATETIME=NULL  
  
  DECLARE @InterviewAppeal int=0  
  DECLARE @InterviewResultID int=0  
  DECLARE @InterviewType INT=0  
  DECLARE @Manager VARCHAR(500)=NULL  
  DECLARE @HiringManagerPhone VARCHAR(50)=NULL  
  DECLARE @HiringManagerExt VARCHAR(6)=NULL  
  DECLARE @HiringManagerEmail VARCHAR(255)=NULL  
  DECLARE @HiringManagerLinkedInUrl VARCHAR(500)=NULL  
  
  
  DECLARE @Venue VARCHAR(500)=NULL  
  DECLARE @PhoneNumber VARCHAR(50)=NULL  
  
  DECLARE @DressCode VARCHAR(100)=NULL  
  DECLARE @InterviewComment VARCHAR(2000)=NULL  
  
  DECLARE @RequirementID int=0  
  DECLARE @CandidateID INT=0    
  DECLARE @url VARCHAR(1000)=NULL  
  DECLARE @ImageUrl VARCHAR(1000)=NULL  
  
  
  DECLARE @VideoLinks VARCHAR(500)=NULL  
  DECLARE @VideoType VARCHAR(100)=NULL  
  DECLARE @GoogleURL Varchar(1000)=NULL  
  DECLARE @EntrancePhoto varchar(100)=NULL  
  DECLARE @InteviewID INT=NULL  
  --DECLARE @InteviewDetailID INT=NULL  
  DECLARE @EntranceFile Varchar(1000)=NULL  
  DECLARE @careerurl VARCHAR(1000)=NULL  
  DECLARE @PointOfContractUserID INT=NULL  
  DECLARE @ClientID INT=NULL  
  DECLARE @TAUrl VARCHAR(250)=NULL

  SELECT @TAurl=KeyValue from AppConfig where KeyText='TalentArbor.SiteURL' AND CompanyID=1  
  SELECT @url=KeyValue from AppConfig where KeyText='SiteURL' AND CompanyID=@CompanyID  
  SELECT @ImageUrl=KeyValue from AppConfig where KeyText='SiteURL.CRA' AND CompanyID=@CompanyID  
  SELECT @careerurl=KeyValue from AppConfig where KeyText='TalentArbor.SiteUrl' AND CompanyID=@CompanyID  
  
  SELECT  @CandidateID=s.CandidateID  
   ,@CandidateName=ISNULL(FirstName, ISNULL(LastName,' '))  
   ,@CandidateEmail=cm.Email  
   ,@RequirementCode=ISNULL(rm.RequirementCode,'--')  
   ,@ClientName=CLM.ClientName  
   ,@RequirementJobTitle=ISNULL(jtlm.JobTitleText ,'--')  
   ,@RequirementJobType=ISNULL(jtm.JobTypeText,'--')  
   ,@RequirementContractType=ISNULL(STUFF((SELECT ', ' +  ctm.ContractTypeText  
     FROM RequirementContractTypeTxn rct  
       inner join ContractTypeMaster ctm on ctm.ContractTypeID=rct.ContractTypeID  
     WHERE rct.RequirementID = rm.RequirementID  
     FOR XML PATH(''), TYPE)  
    .value('.','NVARCHAR(MAX)'),1,2,' '),'--')  
   ,@RequirementDuration=ISNULL(rm.RequirementDuration,'--')   
   ,@RDCreatedDate=ISNULL(CONVERT(VARCHAR(12),rd.CreatedDate,101) ,'--')  
   ,@RequirementOpenDate=ISNULL(CONVERT(VARCHAR(12),RM.RequirementOpenDate,101) ,'--')  
   ,@RequirementAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSE am.BaseAddress END  
   ,@SelectionID=S.SelectionID  
   ,@RequirementID=RM.RequirementID  
   ,@RequirementJobDesc=ISNULL(RM.RequirementJobDescription,'')  
   ,@RequirementClient=CLM.ClientName  
   ,@InterviewDateTime=CONVERT(VARCHAR(10), im.InterviewDateTime, 101) +' ' + CONVERT(VARCHAR(5),im.InterviewDateTime, 14)  
   ,@IntDateTime=im.InterviewDateTime  
   ,@Manager=chm.ClientHiringManagerName   
   ,@HiringManagerPhone=CASE WHEN @InterviewType=2 THEN ISNULL(STUFF(STUFF(REPLACE(chm.Phone,'-',''), 4, 0, '-'), 8, 0, '-'),'') END  
   ,@HiringManagerPhone= CASE WHEN @HiringManagerPhone IS NOT NULL AND chm.Extension IS NOT NULL THEN   
     @HiringManagerPhone +' X ' + chm.Extension       
    END  
   ,@HiringManagerPhone=CASE WHEN im.ManagerPhone IS NOT NULL THEN  
    im.ManagerPhone END  
   ,@HiringManagerEmail=ISNULL(CHM.Email,'')  
   ,@HiringManagerLinkedInUrl=ISNULL(CHM.LinkedInProfile,'')  
   ,@Venue=CHMAM.FullAddress  
   ,@PhoneNumber=IMPhone.PhoneNumber  
   --,@PointOfContractUserID=ISNULL(IND.PointOfContactUserID,0)  
   ,@AMEmail=AccountManager.UserEmail  
   ,@AMExt=AccountManager.Extension  
   ,@AMPhone=CASE WHEN AccountManager.CellPhone IS NOT NULL OR  AccountManager.CellPhone<>'' THEN  
        '<b>Direct Phone : </b>'+AccountManager.CellPhone+'<br/><b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+AccountManager.Extension,'')   
       WHEN AccountManager.WorkPhone<>'908-704-8843' THEN   
        '<b>Direct Phone : </b>'+AccountManager.WorkPhone+'<br/><b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+AccountManager.Extension,'')   
       ELSE '<b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+AccountManager.Extension,'') END  
   --AccountManager.WorkPhone+ISNULL('- Ext :'+@AMExt,'')  
   ,@AMName=AccountManager.DisplayUserName  
   ,@AMLinkedInProfile=AccountManager.LinkedInProfileUrl  
   ,@TLMEmail=TeamLead.UserEmail     
   ,@TREmail=(SELECT STUFF(  
        (  
        SELECT ';'+Emails  
        FROM  
        (          
        SELECT um.UserID,  
           um.UserEmail AS Emails,  
           um.RoleID  
        FROM UserMaster UM WITH (NOLOCK)  
         INNER JOIN RequirementAssignTxn assign WITH (NOLOCK) ON UM.UserID = assign.UserID  
         INNER JOIN RequirementUserTxn TLAM WITH (NOLOCK) ON TLAM.RequirementID = assign.RequirementID  
        WHERE um.IsActive = 1  
          AND um.CompanyID = @CompanyID  
          AND assign.RequirementID = S.RequirementID  
          AND assign.IsRequirementAssignedActive = 1  
        ) users  
        FOR XML PATH('')  
        ), 1, 1, ''))  
   ,@InterviewComment=ISNULL(im.InterviewComment,'')  
     
   ,@VideoLinks=im.VideoLinks  
   ,@InteviewID=IM.InterviewID  
    ,@InteviewDetailsID=CASE WHEN @InterviewDetailID IS NOT NULL AND @InterviewDetailID > 0 THEN @InterviewDetailID  ELSE   
    (Select MAX(InterviewDetailID) FROM  InterviewDetail ID1 WITH(NOLOCK) WHERE ID1.InterviewID = IM.InterviewID)  
    END  
   ,@VideoType=CASE WHEN im.InterviewType=3 THEN 'HireVue'   
    WHEN im.InterviewType=4 THEN 'Skype'  
    WHEN im.InterviewType=5 THEN 'WebEx'  
    WHEN im.InterviewType=6 THEN 'Microsoft Team'  
    WHEN im.InterviewType=7 THEN 'Zoom'  
    END  
    ,@ClientID=CLM.ClientID  
    ,@InterviewResultID=im.InterviewResultID  
    ,@InterviewAppeal=im.InterviewAppeal  
    ,@InterviewType=im.InterviewType  
 FROM [dbo].InterviewMaster IM WITH (NOLOCK)  
  INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID  
  INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID  
  INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID  
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID  
  INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID  
  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID         
  LEFT OUTER JOIN RequirementLocation rl WITH(NOLOCK) ON rl.RequirementID=rm.RequirementID  
  LEFT OUTER JOIN Beta_vw_AddressDetail am WITH(NOLOCK) ON am.AddressID=rl.AddressID  
  LEFT OUTER JOIN JobTypeMaster jtm WITH(NOLOCK) ON rm.JobTypeID=jtm.JobTypeID  
  LEFT OUTER JOIN JobTitleMaster jtlm WITH(NOLOCK) ON jtlm.JobTitleID=rm.JobTitleID    
  LEFT OUTER JOIN RequirementDates rd WITH(NOLOCK) ON rd.RequirementID=rm.RequirementID  
  LEFT JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=rm.RequirementID  
  LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID  
  LEFT JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID  
  LEFT JOIN InterviewDetail IND WITH(NOLOCK) ON IND.InterviewID=IM.InterviewID  
  LEFT JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID=im.ClientHiringManagerID  
  LEFT JOIN ClientHiringManagerContactTxn CHMTxn WITH(NOLOCK) ON chm.ClientHiringManagerID=CHMTxn.ClientHiringManagerID  
  LEFT OUTER JOIN Beta_vw_AddressDetail CHMAM WITH(NOLOCK) ON CHMAM.AddressID=CHMTxn.AddressID  
  LEFT OUTER JOIN InterviewPhoneTxn IMPhone WITH(NOLOCK) ON IMPhone.InterviewID=im.InterviewID  
  LEFT OUTER JOIN InterviewDressCode Idress WITH(NOLOCK) ON Idress.InterviewID=im.InterviewID  
  WHERE im.InterviewID=@InterviewID  
  AND S.CompanyID=@CompanyID  
  
    
  
  ---========== SET Right To Represent Url================================  
  IF (@CRAFromPage='false')  
   BEGIN  
    DECLARE @TalonAccount INT  
    SELECT @TalonAccount=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='Client.AccountType.Talon'  
    IF @ClientAccountTypeID=@TalonAccount  
     BEGIN  
      SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Talon'     
     END  
    ELSE  
     BEGIN  
      SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Rangam'  
     END  
    DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL  
    SET @qs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))  
    SET @qs = @qs + '&aID=' +LTRIM(RTRIM(STR(5)))  
    SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(@UserID)))  
    --SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))  
    --SELECT @encoded=[dbo].[AESEncrypt](@qs)   
    SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))   
    SET @SiteUrl=@SiteUrl+@ActionName+@encoded  
   END  
    --SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA'  
  --===========End of Get URL fro RTR=========================================================================  
    
  
  
  --Get Email Body text  
  select @ClientInterviewTemplateID=ClientInterviewTemplateID FROM ClientInterviewTemplate WITH(NOLOCK) WHERE ClientID=@ClientID   
  AND ClientInterviewTemplateID=@ClientInterviewTemplateID AND  CompanyID=@CompanyID  
  
  IF (@ClientInterviewTemplateID>0)  
   BEGIN  
    SELECT @EmailBody=InterviewTemplateText FROM ClientInterviewTemplate WITH(NOLOCK)   
    WHERE CompanyID=@CompanyID AND ClientInterviewTemplateID=@ClientInterviewTemplateID  
      
    IF @InterviewType=1 -- In Person  
     BEGIN  
      SET @EmailSubject='Face To Face Interview Confirmed With ' + ISNULL(@ClientName,'') +'-' +ISNULL(@RequirementCode,'')  
     END  
    ELSE IF @InterviewType=2 -- In Telephonic  
     BEGIN  
      SET @EmailSubject='Phone Interview Confirmed With ' + ISNULL(@ClientName,'') +'-' +ISNULL(@RequirementCode,'')  
     END  
    ELSE IF @InterviewType IN(3,4,5,6,7) --HireVue = 3,Skype = 4,WebEx = 5,Microsoft Team= 6,Zoom = 7  
     BEGIN                    
      SET @EmailSubject='Video Interview Confirmed With ' + ISNULL(@ClientName,'') +'-' +ISNULL(@RequirementCode,'')  
     END  
     
   IF(@EmailBody IS NOT NULL )  
    BEGIN  
       
     declare @EmailText varchar(max)  
     set @EmailText=@EmailBody  
     DECLARE @FinaleURL VARCHAR(500)  
       
     SET @PointOfContractUserID = (SELECT PointOfContactUserID FROM InterviewDetail WITH(NOLOCK) WHERE InterviewDetailID=@InteviewDetailsID)  
     SET @DressCode=(SELECT ISNULL(DressCode,'') FROM InterviewDetail WHERE InterviewDetailID=@InteviewDetailsID)  
     SET @GoogleURL=(SELECT ISNULL(GoogleMapsUrl,'') FROM InterviewDetail WHERE InterviewDetailID=@InteviewDetailsID)  
     
          
     IF EXISTS(SELECT 1 FROM InterviewDetail WITH(NOLOCK) WHERE InterviewDetailID=@InteviewDetailsID AND EnteranceFile IS NOT NULL AND EnteranceFileName IS NOT NULL)  
      BEGIN  
       SET @EntranceFile=(SELECT EnteranceFileName FROM InterviewDetail WITH(NOLOCK) WHERE InterviewDetailID=@InteviewDetailsID)  
       set @EntrancePhoto=@TAurl+'TalentManagement/Stages/InterviewGetEnterancePhoto?id='+CAST(@InteviewDetailsID as varchar)  
      END  
     ELSE   
      BEGIN  
       SET @EntranceFile=(SELECT  ISNULL(EntranceFileName,'') FROM ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID)  
       set @EntrancePhoto=@url+'/Client/ClientEntrancePhoto?id='+CAST(@ClientID as varchar)  
      END   
     
  
      -- WHEN POINT Of Contact selected.  
     IF(@PointOfContractUserID<>0)  
      BEGIN  
       SELECT @AMEmail=ISNULL(UM.UserEmail,''),@AMExt=ISNULL(UM.Extension,''),  
       @AMPhone=CASE WHEN UM.CellPhone IS NOT NULL OR  UM.CellPhone<>'' THEN  
        '<b>Direct Phone : </b>'+UM.CellPhone+'<br/><b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+UM.Extension,'')   
        WHEN UM.WorkPhone<>'908-704-8843' THEN   
        '<b>Direct Phone : </b>'+UM.WorkPhone+'<br/><b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+UM.Extension,'')   
        ELSE '<b>Phone : </b> 908-704-8843'+ISNULL('- Ext :'+UM.Extension,'') END  
       ,@AMName=ISNULL(UM.DisplayUserName,''),@AMLinkedInProfile=ISNULL(UM.LinkedInProfileUrl,'')  
       FROM UserMaster UM WITH(NOLOCK)  
       WHERE UM.UserID=@PointOfContractUserID  
      END  
  
  
       
     SET @EmailText = Replace(@EmailText,'#SourceProsReqURL#',@careerurl+rtrim(ltrim(str(@RequirementID))));      
     SET @EmailText=REPLACE(@EmailText,'#ManagerEmail#',ISNULL(@HiringManagerEmail,''))  
     SET @EmailText=REPLACE(@EmailText,'#ClientLinkedInUrl#',ISNULL(@HiringManagerLinkedInUrl,''))  
  
     SET @EmailText=REPLACE(@EmailText,'#AccountManagerName#',ISNULL(@AMName,''))  
     SET @EmailText=REPLACE(@EmailText,'#AccountManagerEmail#',ISNULL(@AMEmail,''))  
     SET @EmailText=REPLACE(@EmailText,'#AccountManagerPhone#',ISNULL(@AMPhone,''))  
     SET @EmailText=REPLACE(@EmailText,'#AMLinkedInProfileUrl#',ISNULL(@AMLinkedInProfile,''))  
           
     SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))  
     SET @EmailText=REPLACE(@EmailText,'#CandidatePhone#',ISNULL(@PhoneNumber,''))  
      
       
     SET @EmailText=REPLACE(@EmailText,'#DressCode#',ISNULL(@DressCode,''))  
     SET @EmailText=REPLACE(@EmailText,'#Googleurl#','<a target="_blank" href="'+ISNULL(@GoogleURL,'')+'">Open Google Maps</a>')  
     SET @EmailText=REPLACE(@EmailText,'#Manager#',ISNULL(@Manager,''))  
     SET @EmailText=REPLACE(@EmailText,'#ManagerPhoneNumber#',ISNULL(@HiringManagerPhone,''))  
     SET @EmailText=REPLACE(@EmailText,'#InterviewComment#',ISNULL(@InterviewComment,''))  
     SET @EmailText=REPLACE(@EmailText,'#InterviewDateAndTime#',FORMAT(@IntDateTime, N'""dddd MMMM dd, yyyy hh:mm tt', 'en-US'))  
     SET @EmailText=REPLACE(@EmailText,'#InterviewDate#',CONVERT(VARCHAR(10), @InterviewDateTime, 101))  
     SET @EmailText=REPLACE(@EmailText,'#InterviewTime#',FORMAT(@IntDateTime, N'""hh:mm tt', 'en-US'))            
     SET @EmailText=REPLACE(@EmailText,'#Venue#',ISNULL(@Venue,''))      
  
     SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))  
     SET @EmailText=REPLACE(@EmailText,'#JobDescription#',ISNULL(@RequirementJobDesc,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#',ISNULL(@RequirementDuration,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#',ISNULL(@RequirementAddress,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#',ISNULL(@RequirementJobTitle,''))       
     SET @EmailText=REPLACE(@EmailText,'#JobLocation#',ISNULL(@RequirementAddress,''))  
     SET @EmailText=REPLACE(@EmailText,'#Duration#',ISNULL(@RequirementDuration,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#',ISNULL(@RequirementJobType,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#',ISNULL(@RequirementContractType,''))      
     SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#',ISNULL(@RDCreatedDate,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#',ISNULL(@RequirementOpenDate,''))  
     SET @EmailText=REPLACE(@EmailText,'#RequirementClient#',ISNULL(@RequirementClient,''))       
  
     SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
     SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
     SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))  
  
      /* Added by Nipul on 06-22-2022 for CAB # 7891 */  
     SET @EmailText=REPLACE(@EmailText,'#startdt#',ISNULL(replace(convert(char(10), @IntDateTime, 23), '/', '')+'T'+CONVERT(varchar,@IntDateTime,8),'')) --Added by Nipul on 05/25/2022  
     SET @EmailText=REPLACE(@EmailText,'#enddt#',ISNULL(replace(convert(char(10), @IntDateTime, 23), '/', '')+'T'+CONVERT(varchar,DATEADD(hour,2,@IntDateTime),8),'')) --Added by Nipul on 05/25/2022  
     SET @EmailText=REPLACE(@EmailText,'#dates#',ISNULL(replace(convert(char(10), @IntDateTime, 23), '-', '')+'T'+replace(CONVERT(varchar,@IntDateTime,8),':','')+'Z/'+replace(convert(char(10), @IntDateTime, 23), '-', '')+'T'+replace(CONVERT(varchar,DATEADD(hour,2,@IntDateTime),8),':','')+'Z','')) --Added by Nipul on 05/25/2022  
  
     IF (@UserCellNo IS NULL OR @UserCellNo='')  
      BEGIN  
       SET @EmailText=REPLACE(@EmailText,'#UserCellNo#','')  
      END  
     ELSE  
      BEGIN  
       SET @EmailText=REPLACE(@EmailText,'#UserCellNo#','CellPhone:' + @UserCellNo)  
      END  
      --SET @EmailText=REPLACE(@EmailText,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))  
     SET @EmailText=REPLACE(@EmailText,'#UserDirectPhone#', CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone!='908-704-8843' THEN '<b>Direct Phone : </b>'+@UserWorkPhone ELSE '' END)  
      
     DECLARE @BCCTo VARCHAR(2000)=''  
     IF (@TLMEmail IS NOT NULL OR @TLMEmail<>'')  
      BEGIN  
       SET @BCCTo=ISNULL(@TLMEmail,'') + ';' + ISNULL(@TREmail,'')  
      END  
     ELSE  
      BEGIN  
       SET @BCCTo=ISNULL(@TREmail,'')  
      END  
  
      SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#','')  
      SET @EmailText=REPLACE(@EmailText,'#JobDescription#','')  
      SET @EmailText=REPLACE(@EmailText,'#CandidateName#','')  
      SET @EmailText=REPLACE(@EmailText,'#Manager#','')  
      SET @EmailText=REPLACE(@EmailText,'#Venue#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementClient#','')  
      SET @EmailText=REPLACE(@EmailText,'#InterviewDate#','')  
      SET @EmailText=REPLACE(@EmailText,'#InterviewComment#','')  
      SET @EmailText=REPLACE(@EmailText,'#ManagerPhoneNumber#','')  
      SET @EmailText=REPLACE(@EmailText,'#DressCode#','')  
      SET @EmailText=REPLACE(@EmailText,'#InterviewTime#','')  
      SET @EmailText=REPLACE(@EmailText,'#AccountManagerName#','')  
      SET @EmailText=REPLACE(@EmailText,'#AccountManagerEmail#','')  
      SET @EmailText=REPLACE(@EmailText,'#AccountManagerPhone#','')  
      SET @EmailText=REPLACE(@EmailText,'#AMLinkedInProfileUrl#','')  
      SET @EmailText=REPLACE(@EmailText,'#Googleurl#','')  
      SET @EmailText=REPLACE(@EmailText,'#ClientLinkedInUrl#','')  
      SET @EmailText=REPLACE(@EmailText,'#CandidatePhone#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementCode#','')  
      SET @EmailText=REPLACE(@EmailText,'#InterviewDateAndTime#','')  
      SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#','')  
      SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#','')  
  
       
  
  
       
  
      SELECT CandidateID=@CandidateID  
      ,RequirementID=@RequirementID  
      ,EmailTo=@CandidateEmail  
      ,EmailSubject=@EmailSubject  
      ,EmailBody=@EmailText  
      ,BCCTo= @BCCTo--ISNULL(@TLMEmail,'') + ';' + ISNULL(@TREmail,'')  
      ,CCTo=@AMEmail  
      ,EmailSentTypeID=3 --general EMail to candidate  
      ,EmailForward=@CurrentUserEmail  
      ,FromEmailID=@FromEmailID  
      
   END  
  END   
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

