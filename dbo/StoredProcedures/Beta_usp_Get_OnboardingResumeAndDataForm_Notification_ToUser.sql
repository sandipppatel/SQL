CREATE PROCEDURE [Beta_usp_Get_OnboardingResumeAndDataForm_Notification_ToUser]   
/*  
Author  : HARESH KYADA  
Created On : 01/28/2019  
Description : Selection for Onboarding Resume And Data Form Notification Details...............  
Parameters : EXEC  [dbo].[Beta_usp_Get_OnboardingResumeAndDataForm_Notification_ToUser] 27184704,1586,4,14  
  
Update History:  
 Updated By: Hrishikesh Nangare  
 Date: 21 Feb 2025  
 Description: CompanyID filter commented out for AppConfig table.  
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
  
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalOnboardingResumeAndOnboardingDataFormNotification.cshtml'  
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
  INNER JOIN UserCompanyTxn uct WITH(NOLOCK)  
   ON uct.UserID=um.UserID   
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
   ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1      
  WHERE UM.UserID=@UserID   
   AND uct.ClientAccountTypeID=@ClientAccountTypeID  
   AND UCT.CompanyID=@CompanyID  
  
  
    
  DECLARE @CandidateName VARCHAR(150)=NULL  
    
  DECLARE @ClientID VARCHAR(20)=NULL  
  
  DECLARE @ClientName VARCHAR(200)=NULL  
  DECLARE @AMName VARCHAR(50)=NULL  
  DECLARE @RequirementCode VARCHAR(50)=NULL  
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL    
  DECLARE @RequirementAddress VARCHAR(150)=NULL  
    
  DECLARE @Skills VARCHAR(1000)=NULL  
  DECLARE @Comments VARCHAR(2000)=NULL  
  
  DECLARE @HireType VARCHAR(50)=NULL  
  DECLARE @BillRate VARCHAR(10)=NULL    
  DECLARE @PayRate VARCHAR(20)=NULL  
  DECLARE @OverTimeRate VARCHAR(20)=NULL  
  DECLARE @ActualBillRate VARCHAR(20)=NULL  
  DECLARE @PerDiemRate VARCHAR(20)=NULL  
  DECLARE @PayRateType VARCHAR(50)=NULL  
    
  DECLARE @TLMEmail VARCHAR(255)=NULL  
  DECLARE @AMEmail VARCHAR(255)=NULL  
  
  DECLARE @RequirementID int=0  
  DECLARE @CandidateID INT=0  
  DECLARE @OfferID varchar(30)=NULL  
  DECLARE @SelID varchar(30)=NULL  
  DECLARE @DivisionID varchar(30)=NULL  
  
  DECLARE @url VARCHAR(1000)=NULL  
  SELECT @url=KeyValue from AppConfig   
  WHERE KeyText='TalentArbor.SiteURL'   
  AND CompanyID=1  
  
  SELECT @CandidateID=s.CandidateID  
   ,@CandidateName=ISNULL(nullif(CONCAT(CC.FirstName,' ',NULLIF(CONCAT(CC.LastName,' '),' ')),''),CC.Email)  
   ,@HireType=ISNULL(HSM.HiringStatusText,'')  
   ,@ClientName=ISNULL(CM.ClientName,'')  
   ,@RequirementCode=ISNULL(RM.RequirementCode,'')  
   ,@RequirementJobTitle=ISNULL(JTM.JobTitleText,'')  
   ,@RequirementID=RM.RequirementID  
   ,@RequirementAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSe  AD.CityName +','+ Ad.StateName +' ' + ad.ZIPCode END  
   ,@AMName=ISNULL(ACname.DisplayUserName,'')  
   ,@AMEmail=ACname.UserEmail  
   ,@TLMEmail=TeamLead.UserEmail  
   ,@BillRate='$'+ LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(OAM.BillRateFromClient,0)))))  
   ,@PayRate='$'+ LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(OAM.PayRateToCandidate,0)))))  
   ,@OverTimeRate= '$'+ LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(oam.OverTimeBillRate,0)))))  
   ,@PayRateType=ISNULL(PTM.PayRateTypeText,'')  
   ,@ActualBillRate='$'+ LTRIM(RTRIM(CONVERT(VARCHAR(20),(ISNULL(OAM.ActualBillRate,0)))))  
   ,@Comments=ISNULL(HBDC.BackgroundComment,'')  
   ,@OfferID=ltrim(rtrim(str(OAm.OfferAcceptedID)))  
   ,@SelID=ltrim(rtrim(str(s.SelectionID)))  
   ,@DivisionID =ltrim(rtrim(str(cchecks.ClientDivisionID)))  
   ,@ClientID=RM.ClientID  
  FROM Selection s WITH(NOLOCK)  
  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID=S.SelectionID  
  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=s.SelectionID  
  INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID  
  INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAm.OfferAcceptedID=OAT.OfferAcceptedID  
  
  INNER JOIN PayRateTypeMaster PTM WITH(NOLOCK) ON PTM.PayRateTypeID=OAM.PayRateTypeID  
  LEFT OUTER JOIN OfferAcceptedPerDiem OAPD WITH (NOLOCK) ON OAPD.OfferAcceptedID = OAM.OfferAcceptedID  
  INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)ON HSM.HiringStatusID=OAM.HiringStatusID  
  LEFT JOIN HiringBackgroundAndDrugCheck HBDC WITH(NOLOCK)  
   ON OAM.OfferAcceptedID=HBDC.OfferAcceptedID  
  
  INNER JOIN CandidateMaster CC WITH(NOLOCK)ON CC.CandidateID=S.CandidateID  
      
  INNER JOIN RequirementMaster RM WITH(NOLOCK)ON RM.RequirementID=S.RequirementID  
  INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID  
  INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID=RM.ClientID         
  INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)ON RUT.RequirementID=RM.RequirementID  
  LEFT OUTER join UserMaster ACname WITH(NOLOCK)ON ACname.UserID=RUT.AccountManager  
  LEFT JOIN UserMaster TeamLead WITH(NOLOCK) ON RUT.TeamLead=TeamLead.UserID  
  LEFT JOIN RequirementLocation RL  WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID  
  LEFT JOIN Beta_vw_AddressDetail AD WITH (NOLOCK) ON AD.AddressID = RL.AddressID  
  LEFT JOIN (  
      SELECT ucc.OfferAcceptedID,ucc.ClientDivisionID,  
      ROW_NUMBER() OVER(order BY UserClientCheckID desc)destrank  
      FROM UserClientChecks   ucc  
     )cchecks ON cchecks.OfferAcceptedID=OAT.OfferAcceptedID AND cchecks.destrank=1   
  WHERE s.SelectionID=@SelectionID   
   AND MS.ActionTaken=7   
   AND SS.ActionID=7  
   AND ss.CompanyID=@CompanyID  
     
  IF(@EmailBody IS NOT NULL )  
   BEGIN  
    declare @reqCode varchar(500)  
    declare @EmailText varchar(max)  
      
    set @EmailText=@EmailBody  
      
    DECLARE @FinaleURL VARCHAR(500)  
    --http://localhost:52728/en-us/Front/Stages/ViewSubmissionDetails?selid=10949189  
    SET @FinaleURL=@url+'TalentManagement/HumanResource/BackgroundCheck/'+@OfferID+'?selid='+@SelID+'&cid='+ltrim(rtrim(str(@candidateID)))+'&rid='+ltrim(rtrim(str(@RequirementID)))+'&rd=1'  
       
    set @reqCode='New '+ISNULL(@ClientName,'')+' Offer - '+ ISNULL(@RequirementCode,'') + ' - '+ ISNULL(@CandidateName,'')  
      
      
    SET @EmailText=REPLACE(@EmailText,'#BGCheckURL#',isnull(@FinaleURL,'#'))  
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',isnull(@CandidateName,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',str(@RequirementID))  
    SET @EmailText=REPLACE(@EmailText,'#JobTitle#',isnull(@RequirementJobTitle,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',ltrim(rtrim(STR(@RequirementID))))  
    SET @EmailText=REPLACE(@EmailText,'#Worklocation#',isnull(@RequirementAddress,''))  
    SET @EmailText=REPLACE(@EmailText,'#ClientName#',isnull(@ClientName,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#Comments#',isnull(@Comments,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#AMName#',isnull(@AMName,''))  
    SET @EmailText=REPLACE(@EmailText,'#Hiretype#',isnull(@HireType,''))  
    SET @EmailText=REPLACE(@EmailText,'#Billrate#',isnull(@BillRate,''))  
    SET @EmailText=REPLACE(@EmailText,'#Payrate#',isnull(@PayRate,''))  
    SET @EmailText=REPLACE(@EmailText,'#OTrate#',isnull(@OverTimeRate,''))  
    SET @EmailText=REPLACE(@EmailText,'#PayRateType#',isnull(@PayRateType,''))   
                SET @EmailText=REPLACE(@EmailText,'#ActualBillRate#',isnull(@ActualBillRate,''))   
  
  
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))  
      
      
    ----==============set subject based on resume status======================-  
    ----========set email to and cc based on resume status==================---  
    DECLARE @EmailTo VARCHAR(1000)=NULL  
    SELECT @EmailTo=KeyValue from AppConfig   
    WHERE KeyText='RCI.Common.HR'   
    --AND CompanyID=@CompanyID  
  
    IF @AMEmail IS NOT NULL OR @AMEmail<>''  
     BEGIN  
      SET @EmailTo=@EmailTo +';' +@AMEmail   
     END  
  
    IF @TLMEmail IS NOT NULL OR @TLMEmail<>''  
     BEGIN  
      SET @EmailTo=@EmailTo +';'+@TLMEmail  
     END  
      
    DECLARE @ID INT=0  
      
    SELECT RequirementID=@RequirementID  
      ,EmailTo=@EmailTo  
      ,EmailSubject=@reqCode  
      ,EmailBody=@EmailText  
      ,BCCTo = NULL  
      ,CCTo = NULL  
      ,EmailSentTypeID = 8--general EMail to user //need to set 8 on live  
      ,EmailForward=@CurrentUserEmail  
      ,FromEmailID=@FromEmailID  
      ,SelectionID=@SelID  
  
  
   END    
     
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

