CREATE PROCEDURE [Beta_usp_Get_ClientChecks_On_OfferAccepted_Notification_ToUser]   
/*  
Author  : HARESH KYADA  
Created On : 01/28/2019  
Description : Selection for Onboarding Resume And Data Form Notification Details...............  
Parameters : EXEC  [dbo].[Beta_usp_Get_OnboardingResumeAndDataForm_Notification_ToUser] 10928206,1081,1  
*/  
@SelectionID INT = 0   
,@UserID INT=0  
,@ClientAccountTypeID INT=0  
,@CompanyID TINYINT=0    
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  
  DECLARE @EmailBody VARCHAR(max)=NULL  
  
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalClientChecksStatusOnOfferAccepeted.cshtml'  
   AND CompanyID=@CompanyID  
    
  DECLARE @FromEmailID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  
  SELECT @Ext=Extension,  
   @FromEmailID=FM.FromEmailID,  
   @CurrentUserEmail=FM.Email,  
   @CurrentUserName=UM.DisplayUserName   
   ,@LoginUserEmail=um.UserEmail  
  FROM UserMaster UM WITH(NOLOCK)  
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK)  
    ON UCT.UserID=UM.UserID  
   INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
    ON FM.FromEmailID=uct.FromEmailID AND FM.IsActive=1       
   WHERE UM.UserID=@UserID   
    AND uct.ClientAccountTypeID=@ClientAccountTypeID  
    AND UCT.CompanyID=@CompanyID  
  
  DECLARE @EmailTo VARCHAR(1000)=NULL  
  
  DECLARE @CandidateName VARCHAR(150)=NULL  
  DECLARE @CandidateEmail VARCHAR(255)=NULL  
  DECLARE @CandidateMobile VARCHAR(20)=NULL  
  DECLARE @CandidateHome VARCHAR(20)=NULL  
  DECLARE @Candidatework VARCHAR(20)=NULL  
  
  DECLARE @ClientName VARCHAR(200)=NULL  
  DECLARE @OperatingCompanies VARCHAR(250)=NULL  
  DECLARE @RequirementCode VARCHAR(50)=NULL  
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL    
    
    
    
  
  DECLARE @DivisionID INT=0  
  DECLARE @ClientID INT=0  
  DECLARE @RequirementID INT=0  
  DECLARE @CandidateID INT=0  
  DECLARE @OfferID INT=0  
  DECLARE @SelID VARCHAR(30)=NULL  
    
  DECLARE @url VARCHAR(1000)=NULL  
  SELECT @url=KeyValue from AppConfig where KeyText='TalentArbor.SiteURL' AND CompanyID=1  
  
  SELECT @CandidateID=s.CandidateID  
   ,@CandidateName=ISNULL(nullif(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.Email)  
   ,@CandidateEmail=ISNULL(cc.Email,'')  
   ,@CandidateHome=ISNULL(stuff(stuff(cc.Home, 4, 0, '-'), 8, 0, '-'),'')  
   ,@CandidateMobile=ISNULL(stuff(stuff(cc.Mobile, 4, 0, '-'), 8, 0, '-'),'')  
   ,@Candidatework=ISNULL(stuff(stuff(cc.Work, 4, 0, '-'), 8, 0, '-'),'')  
   ,@ClientName=ISNULL(CM.ClientName,'')  
   ,@RequirementCode=ISNULL(RM.RequirementCode,'')  
   ,@RequirementJobTitle=ISNULL(JTM.JobTitleText,'')  
   ,@RequirementID=RM.RequirementID  
   ,@OfferID=OAM.OfferAcceptedID  
   ,@SelID=ltrim(rtrim(str(s.SelectionID)))  
   ,@DivisionID =cchecks.ClientDivisionID  
   ,@OperatingCompanies=ISNULL(cchecks.DivisionTypeText,'')  
   ,@ClientID=RM.ClientID  
   ,@EmailTo=(SELECT STUFF(  
        (  
        SELECT ';'+Emails  
        FROM  
        (  
        SELECT um.UserEmail AS Emails             
        FROM UserMaster UM WITH (NOLOCK)  
        INNER JOIN RequirementBusinessDevelopmentManagerUserTxn RBDM WITH(NOLOCK)ON RBDM.BDMUserID=um.UserID  
        WHERE um.IsActive = 1 AND um.CompanyID = @CompanyID AND RBDM.RequirementID=RM.RequirementID  
        UNION ALL  
        SELECT um.UserEmail AS Emails             
        FROM UserMaster UM WITH (NOLOCK)  
         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.AccountManager = UM.UserID           
        WHERE um.IsActive = 1 AND um.CompanyID = @CompanyID AND RUT.RequirementID = RM.RequirementID   
        UNION ALL  
        SELECT um.UserEmail AS Emails             
        FROM UserMaster UM WITH (NOLOCK)  
         INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.TeamLead = UM.UserID           
        WHERE um.IsActive = 1 AND um.CompanyID = @CompanyID AND RUT.RequirementID = RM.RequirementID   
        ) users  
        FOR XML PATH('')  
        ), 1, 1, ''))  
  
  
  FROM Selection s WITH(NOLOCK)  
  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID=S.SelectionID  
  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=s.SelectionID  
  INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID  
  INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAm.OfferAcceptedID=OAT.OfferAcceptedID  
    
  INNER JOIN CandidateMaster CC WITH(NOLOCK)ON CC.CandidateID=S.CandidateID  
      
  INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=S.RequirementID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID  
  INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID=RM.ClientID         
  LEFT JOIN (  
      SELECT ucc.OfferAcceptedID,ucc.ClientDivisionID,cd.DivisionTypeText,  
      ROW_NUMBER() OVER(order BY UserClientCheckID desc)destrank  
      FROM UserClientChecks   ucc  
      LEFT JOIN ClientDivision CD WITH(NOLOCK) ON CD.ClientDivisionID=ucc.ClientDivisionID  
     )cchecks ON cchecks.OfferAcceptedID=OAT.OfferAcceptedID AND cchecks.destrank=1   
  WHERE s.SelectionID=@SelectionID   
   AND MS.ActionTaken=7   
   AND SS.ActionID=7  
   AND ss.CompanyID=@CompanyID  
    
  
      
  DECLARE @HTMLTable VARCHAR(MAX)  
  ;WITH tmp AS (  
   SELECT cm.ClientName  
    ,ChkM.Checks  
    ,ccs.Summary  
    ,TOC.TOCSummary  
    ,toc.TypeOfCheck  
    ,ccs.BackgroundAgency  
    ,ccs.IsESignAcceptable  
    ,ccs.IMPComplianceNotes  
    ,ccs.ClientCheckID  
    ,CCs.ClientDivisionID  
    ,CD.DivisionTypeText  
   FROM ClientChecks CCs WITH (NOLOCK)  
    INNER JOIN CheckMaster ChkM WITH (NOLOCK)ON chkm.CheckID=CCs.CheckID  
    INNER JOIN ClientMaster cm WITH (NOLOCK) ON cm.ClientID=CCs.ClientID  
    LEFT JOIN TypesOfChecks TOC WITH (NOLOCK)ON TOC.ClientCheckID=CCs.ClientCheckID  
    LEFT JOIN ClientDivision CD WITH (NOLOCK)ON CD.ClientDivisionID = CCs.ClientDivisionID        
   WHERE CM.CompanyID=@CompanyID AND cm.ClientID= @ClientID AND   
    (((@DivisionID IS NULL OR @DivisionID = 0) AND 1=1)  
    OR  
    (@DivisionID IS NOT NULL AND @DivisionID > 0)   
     AND  (ccs.ClientDivisionID IS NULL OR ccs.ClientDivisionID = @DivisionID))   
    )  
    
  SELECT ccs.Checks  
        ,ccs.BackgroundAgency   
   ,ccs.IsESignAcceptable  
   ,ccs.IMPComplianceNotes  
   ,ccs.Summary  
   ,ccs.TypeOfCheck  
   ,ccs.TOCSummary  
   ,UserComment  
  INTO #table FROM tmp ccs     
  LEFT JOIN UserClientChecks UCCs WITH (NOLOCK)   
   ON UCCs.ClientCheckID=ccs.ClientCheckID  
  AND UCCs.OfferAcceptedID = @OfferID  
   AND UCCs.CompanyID=@CompanyID   
  
  SET @HTMLTable = '<table  style="font-size: 12px;color: #333333;width: 100%;border-width: 1px;border-color: #dfdfdf;border-collapse: collapse;" border="1"><thead><tr>  
    <th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">Checks</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;">BackgroundAgency</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> IsESignAcceptable</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> IMPComplianceNotes</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> Summary</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> TypeOfCheck</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> TOCSummary</th>'  
    +'<th style="font-size: 12px;background-color: #C5C6C6;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;text-align: left;"> UserComment</th>'  
    +'</tr></thead><tbody>'  
  
  SELECT @HTMLTable += '<tr style="background-color: #ffffff;" >'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(Checks,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(BackgroundAgency,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+CASE WHEN IsESignAcceptable=1 THEN 'Yes' ELSE 'No' END+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(IMPComplianceNotes,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(Summary,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(TypeOfCheck,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(TOCSummary,'--')+'</td>'  
    +'<td style="font-size: 12px;border-width: 1px;padding: 8px;border-style: solid;border-color: #dfdfdf;">'+ISNULL(UserComment,'--')+'</td>'  
   +'</tr>'  
  FROM #table  
     
  
  SET @HTMLTable+='</tbody></table>'  
  
  DROP TABLE #table  
  
  
  IF(@EmailBody IS NOT NULL )  
   BEGIN  
    declare @reqCode varchar(500)  
    declare @EmailText varchar(max)  
      
    set @EmailText=@EmailBody  
      
    DECLARE @FinaleURL VARCHAR(500)  
    --http://localhost:52728/en-us/Front/Stages/ViewSubmissionDetails?selid=10949189  
    SET @FinaleURL=@url+'TalentManagement/HumanResource/ClientChecks/'+ltrim(rtrim(str(@OfferID)))+'?selid='+@SelID+'&cid='+ltrim(rtrim(str(@candidateID)))+'&rid='+ltrim(rtrim(str(@RequirementID)))+'&rd=1&divisionID='+ltrim(rtrim(str(@DivisionID)))+'&clientID='+ltrim(rtrim(str(@ClientID)))+'&aid=7'  
       
  
    SET @reqCode='OnBoarding Status - '+ISNULL(@CandidateName,'')+ ' - '+ISNULL(@RequirementCode,'')  
      
    SET @EmailText=REPLACE(@EmailText,'#BGCheckURL#',isnull(@FinaleURL,'#'))  
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',@CandidateName)  
    SET @EmailText=REPLACE(@EmailText,'#CandidateID#',isnull(@CandidateID,''))  
    SET @EmailText=REPLACE(@EmailText,'#Email#',@CandidateEmail)  
    SET @EmailText=REPLACE(@EmailText,'#HomePhone#',@CandidateHome)  
    SET @EmailText=REPLACE(@EmailText,'#Mobile#',@CandidateMobile)  
    SET @EmailText=REPLACE(@EmailText,'#WorkPhone#',@Candidatework)  
  
  
    SET @EmailText=REPLACE(@EmailText,'#JobCode#',@RequirementCode)  
    SET @EmailText=REPLACE(@EmailText,'#JobTitle#',@RequirementJobTitle)  
    SET @EmailText=REPLACE(@EmailText,'#Client#',@ClientName)  
    SET @EmailText=REPLACE(@EmailText,'#OperatingCompanies#',@OperatingCompanies)  
    SET @EmailText=REPLACE(@EmailText,'#ClientCheck#',ISNULL(@HTMLTable,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))  
      
      
    ----==============set subject based on resume status======================-  
    ----========set email to and cc based on resume status==================---  
      
    DECLARE @ID INT=0  
      
    SELECT RequirementID=@RequirementID  
      ,EmailTo=@EmailTo  
      ,EmailSubject=@reqCode  
      ,EmailBody=@EmailText  
      ,BCCTo=NULL  
      ,CCTo=NULL  
      ,EmailSentTypeID=4 --general EMail to user 'system generated' do not chage this sent type ID 4 to other ID   
      ,EmailForward=@CurrentUserEmail  
      ,FromEmailID=@FromEmailID  
      
  
   END    
     
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

