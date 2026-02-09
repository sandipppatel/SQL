  
CREATE PROCEDURE [Beta_usp_Insert_InterviewSchedule_Notification_ToUser]   
/*  
Author  : HARESH KYADA  
Created On : 11/16/2018  
Description : Selection for Interview Schedule Notification Details...............  
Parameters : EXEC  [dbo].[Beta_usp_Insert_InterviewSchedule_Notification_ToUser]   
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
  
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalInterviewScheduleEmail.cshtml'  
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
  DECLARE @RequirementCode VARCHAR(50)=NULL  
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL  
  DECLARE @RequirementJobType VARCHAR(150)=NULL  
  DECLARE @RequirementContractType VARCHAR(150)=NULL  
  DECLARE @RequirementDuration VARCHAR(100)=NULL  
  
  DECLARE @RDCreatedDate VARCHAR(12)=NULL  
  DECLARE @RequirementOpenDate VARCHAR(12)=NULL  
  DECLARE @RequirementAddress VARCHAR(150)=NULL    
  DECLARE @RequirementClient VARCHAR(250)=NULL  
  
  DECLARE @InterviewDateTime VARCHAR(25)=NULL    
  
  DECLARE @RequirementID int=0  
  DECLARE @CandidateID INT=0    
  DECLARE @url VARCHAR(1000)=NULL  
  
  SELECT @url=KeyValue from AppConfig where KeyText='TalentArbor.SiteURL' AND CompanyID=1  
  
  SELECT  @CandidateID=s.CandidateID  
   ,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')   
   ,@RequirementCode=isnull(rm.RequirementCode,'--')  
   ,@RequirementJobTitle=isnull(jtlm.JobTitleText ,'--')  
   ,@RequirementJobType=isnull(jtm.JobTypeText,'--')  
   ,@RequirementContractType=isnull(STUFF((SELECT ', ' +  ctm.ContractTypeText  
     FROM RequirementContractTypeTxn rct  
       inner join ContractTypeMaster ctm on ctm.ContractTypeID=rct.ContractTypeID  
     WHERE rct.RequirementID = rm.RequirementID  
     FOR XML PATH(''), TYPE)  
    .value('.','NVARCHAR(MAX)'),1,2,' '),'--')  
   ,@RequirementDuration=isnull(rm.RequirementDuration,'--')   
   ,@RDCreatedDate=ISNULL(CONVERT(VARCHAR(12),rd.CreatedDate,101) ,'--')  
   ,@RequirementOpenDate=ISNULL(CONVERT(VARCHAR(12),RM.RequirementOpenDate,101) ,'--')  
   ,@RequirementAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSE am.BaseAddress END  
   ,@SelectionID=S.SelectionID  
   ,@RequirementID=RM.RequirementID  
   ,@RequirementClient=CLM.ClientName  
   ,@InterviewDateTime=CONVERT(VARCHAR(10), im.InterviewDateTime, 101) +' ' + convert(VARCHAR(5),im.InterviewDateTime, 14)  
  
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
    
  WHERE s.SelectionID=@SelectionID     
  AND S.CompanyID=@CompanyID  
     
  IF(@EmailBody IS NOT NULL )  
   BEGIN  
    declare @reqCode varchar(50)  
    declare @EmailText varchar(max)  
    set @EmailText=@EmailBody  
      
    DECLARE @FinaleURL VARCHAR(500)  
    --http://localhost:52728/en-us/Front/Stages/ViewSubmissionDetails?selid=10949189  
      
    set @reqCode=@RequirementCode  
       
    SET @EmailText = Replace(@EmailText,'#SourceProsReqURL#',@url +'TalentManagement/Requirement/Details/'+rtrim(ltrim(str(@RequirementID))));  
    --SET @EmailText = Replace(@EmailText,'#SubmissionDetailUrl#',@url +'Stages/submissiondetails/?selid='+rtrim(ltrim(str(@SelectionID))) +'&aid=3')  
      
  
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',ISNULL(@RequirementCode,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#',ISNULL(@RequirementJobTitle,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#',ISNULL(@RequirementJobType,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#',ISNULL(@RequirementContractType,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#',ISNULL(@RequirementDuration,''))  
    SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#',ISNULL(@RDCreatedDate,''))  
  
    SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#',ISNULL(@RequirementOpenDate,''))  
    SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#',ISNULL(@RequirementAddress,''))  
  
  
    SET @EmailText=REPLACE(@EmailText,'#RequirementClient#',ISNULL(@RequirementClient,''))  
    SET @EmailText=REPLACE(@EmailText,'#InterviewDateTime#',ISNULL(@InterviewDateTime,''))  
  
  
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))  
      
      
      
      
    ----==============set subject based on resume status======================-  
    ----========set email to and cc based on resume status==================---  
    DECLARE @EmailTo VARCHAR(1000)=NULL  
    SELECT @EmailTo=KeyValue from AppConfig where KeyText='Notification.Interview.EmailTo' AND CompanyID=@CompanyID  
  
      
    SET @RequirementCode='Interview Schedule for '+ ISNULL(@RequirementCode,'')  
    DECLARE @ID INT=0  
      
    EXEC Beta_usp_IU_EmailNotificationToUser    
     @EmailTo,  
     NULL,  
     NULL,  
     @RequirementCode,  
     @EmailText,  
     @FromEmailID,  
     @UserID,  
     @CompanyID,  
     @ID OUTPUT  
  
   END    
     
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

