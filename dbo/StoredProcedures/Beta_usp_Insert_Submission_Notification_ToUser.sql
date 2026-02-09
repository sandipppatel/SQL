CREATE PROCEDURE[dbo].[Beta_usp_Insert_Submission_Notification_ToUser]           
/*          
Author  : HARESH KYADA          
Created On : 11/16/2018          
Description : Selection for Submission Notification Details...............          
Parameters : EXEC  [dbo].[Beta_usp_Insert_Submission_Notification_ToUser] 5413740,1081,1                  
*/          
--===============================================================      
--S.NO  Name    Date    Desc      
--1   Srishti Gaur  24/04/2025   Changed SiteURL to TalentArbor.SiteUrl      
--2   Ravisha Joshi  05 May 2025   Added UserCompanyTxn to check for Companyid      
--3   Brijesh    23 May 2025   Removed companyusertypeid condition from userdetails binding query, causing issue for sourceabled users  
--4   Ravisha    10 Jul 2025   Add aid in querystring for ViewSubmissionDetail link
--================================================================      
@SelectionID INT = 0           
,@UserID INT=0          
,@CompanyID TINYINT=0            
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON          
          
          
  DECLARE @EmailBody VARCHAR(max)=NULL          
          
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalSubmissionNotification.cshtml'          
   AND CompanyID=@CompanyID          
            
  DECLARE @FromEmailID INT=0          
  DECLARE @Ext VARCHAR(5)=NULL          
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL          
  DECLARE @CurrentUserName VARCHAR(50)=''          
  DECLARE @LoginUserEmail VARCHAR(50)=''          
          
 SELECT           
   @Ext=ISNULL(Extension,''),          
   @FromEmailID=FM.FromEmailID,          
   @CurrentUserEmail=FM.Email,          
   @CurrentUserName=UM.DisplayUserName           
   ,@LoginUserEmail=um.UserEmail            
FROM UserMaster UM WITH(NOLOCK)          
INNER JOIN usercompanyTxn ut WITH(NOLOCK)          
   ON ut.userID = UM.userID         
INNER JOIN FromEmailMaster FM WITH(NOLOCK)          
   ON FM.FromEmailID = ut.FromEmailID AND FM.IsActive = 1          
WHERE UM.UserID = @UserID 
  AND ut.CompanyID = @CompanyID
  AND (
      @CompanyID <> 1 
      OR (@CompanyID = 1 AND ut.ClientAccountTypeID = 1)
  )        
          
  DECLARE @TLAMEmail VARCHAR(2000)=NULL          
  DECLARE @TREmails VARCHAR(2000)=NULL          
  DECLARE @CandidateName VARCHAR(150)=NULL          
  DECLARE @RequirementCode VARCHAR(100)=NULL          
  DECLARE @RequirementJobTitle VARCHAR(150)=NULL          
  DECLARE @RequirementJobType VARCHAR(150)=NULL          
  DECLARE @RequirementContractType VARCHAR(150)=NULL          
  DECLARE @RequirementDuration VARCHAR(100)=NULL          
          
  DECLARE @RDCreatedDate VARCHAR(12)=NULL          
  DECLARE @RequirementOpenDate VARCHAR(12)=NULL          
  DECLARE @RequirementAddress VARCHAR(150)=NULL          
            
  DECLARE @SubmissionBillRate VARCHAR(15)=NULL          
  DECLARE @SubmissionPayRate VARCHAR(15)=NULL          
  DECLARE @SubmissionPRTypeText VARCHAR(15)=NULL          
  DECLARE @RequirementID int=0          
  DECLARE @CandidateID INT=0          
  DECLARE @SubmissionStatusText VARCHAR(20)=NULL          
  DECLARE @SubmissionStatus INT=NULL          
  DECLARE @url VARCHAR(1000)=NULL          
  DECLARE @Comments VARCHAR(1000)=NULL          
  DECLARE @IntensityComment VARCHAR(500)=NULL        
  DECLARE @SubmissionID INT = 0 -- Nipul- 04-Sep-2019          
          
  DECLARE @DSDEmails VARCHAR(2000)=NULL -- Sweta Rana          
  DECLARE @DSDEmailsReplacement Varchar(200) = NULL --Sweta Rana -- Added when DSD Emails is null value will be replaced from Key          
          
  SELECT @url= KeyValue from AppConfig where KeyText='TalentArbor.SiteUrl'          
          
  SELECT @DSDEmailsReplacement=KeyValue from AppConfig where KeyText='RCI.DSDEmailReplace' AND CompanyID=@CompanyID          
          
  SELECT  @CandidateID=s.CandidateID          
   ,@CandidateName=ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),'--')           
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
   ,@RequirementAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSE ISNULL(am.BaseAddress,'--') END          
   ,@SubmissionBillRate=ISNULL(sm.BillRateFromClient,'--')          
   ,@SubmissionPRTypeText=ISNULL(ptm.PayRateTypeText,'--')          
   ,@SubmissionPayRate=ISNULL(sm.PayRateToCandidate,'--')          
   ,@SelectionID=S.SelectionID          
   ,@RequirementID=RM.RequirementID          
   ,@TREmails=(SELECT STUFF(          
        (          
        SELECT ';'+Emails          
        FROM          
        (          
        SELECT NULL AS UserID,          
           um.UserEmail AS Emails,          
           um.RoleID          
        FROM UserMaster UM WITH (NOLOCK)      
  inner join usercompanytxn uct with(nolock) on uct.UserID = um.UserID  
        WHERE um.IsActive = 1          
          AND uct.CompanyID = @CompanyID          
          AND Um.UserID = SU.UserID          
        UNION ALL          
        SELECT um.UserID,          
           um.UserEmail AS Emails,          
           um.RoleID          
        FROM UserMaster UM WITH (NOLOCK)          
         INNER JOIN RequirementAssignTxn assign WITH (NOLOCK) ON UM.UserID = assign.UserID          
         INNER JOIN RequirementUserTxn TLAM WITH (NOLOCK) ON TLAM.RequirementID = assign.RequirementID       
   inner join usercompanytxn uct with(nolock) on uct.UserID = um.UserID  
        WHERE um.IsActive = 1          
          AND uct.CompanyID = @CompanyID          
          AND assign.RequirementID = s.RequirementID          
          AND assign.IsRequirementAssignedActive = 1          
        ) users          
        FOR XML PATH('')          
        ), 1, 1, ''))          
   ,@TLAMEmail=(SELECT 'staffing@rangam.com;' + STUFF((          
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN RequirementUserTxn TLAM WITH(NOLOCK)          
     ON TLAM.RequirementID=rm.RequirementID          
           
    LEFT JOIN (          
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK)    
    inner join usercompanytxn uct with(nolock) on uct.UserID = um.UserID  
       WHERE um.IsActive=1 AND uct.CompanyID=@CompanyID           
      )users ON users.UserID=TLAM.TeamLead or users.UserID=TLAM.AccountManager OR users.UserID = TLAM.SDMID                 
    WHERE rm.RequirementID=s.RequirementID           
    FOR XML PATH('')),1,1,''))          
          
    ,@DSDEmails=(SELECT STUFF((          
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN RequirementUserTxn DSD WITH(NOLOCK)          
     ON DSD.RequirementID=rm.RequirementID          
           
    LEFT JOIN (          
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK)     
    inner join usercompanytxn uct with(nolock) on uct.UserID = um.UserID  
       WHERE um.IsActive=1 AND uct.CompanyID=@CompanyID           
      )users ON users.UserID=DSD.DSDID                  
    WHERE rm.RequirementID=s.RequirementID           
    FOR XML PATH('')),1,1,''))          
          
     ,@SubmissionStatusText=CASE WHEN SM.SubmissionStatus =2 THEN 'Submitted'                
     WHEN INS.ResumeStatus=6 THEN 'Ready for Submission'          
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3  THEN 'Reject'          
     WHEN INS.ResumeStatus=1 THEN 'Accept'          
     WHEN INS.ResumeStatus=2 THEN 'On hold'          
     WHEN INS.ResumeStatus=4 THEN 'Pending Action'          
     WHEN INS.ResumeStatus=5 THEN 'Under Review'               
     WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN           
      'Pending Action'          
     ELSE                
      'Pending Action'           
     END          
   ,@SubmissionStatus=CASE WHEN SM.SubmissionStatus =2 THEN 7               
     WHEN INS.ResumeStatus=6 THEN 6          
     WHEN INS.ResumeStatus=0 OR INS.ResumeStatus=3  THEN 3          
     WHEN INS.ResumeStatus=1 THEN 1          
     WHEN INS.ResumeStatus=2 THEN 2          
     WHEN INS.ResumeStatus=4 THEN 4          
     WHEN INS.ResumeStatus=5 THEN 5          
  WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN           
      4          
     ELSE                
      4          
     END           
     ,@Comments=SC.SubmissionComment          
     ,@SubmissionID = sm.SubmissionID -- Nipul- 04-Sep-2019          
  ,@IntensityComment=IntensityComment        
 from Selection s with(nolock)          
  inner join SingleSelection ss with(nolock) on ss.SelectionID=s.SelectionID          
  inner join MultipleSelection ms with(nolock) on ms.SelectionID=s.SelectionID and ms.ActionTaken=3          
  LEFT JOIN(          
   SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID           
    FROM IntensityDetailSelection WITH (NOLOCK)           
    GROUP BY SelectionID          
   ) as Reviews on Reviews.SelectionID=S.SelectionID          
   LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)           
    ON ins.IntensityDetailID=Reviews.IntensityDetailID          
          
  inner join SubmissionTXN stxn with(nolock) on stxn.MultipleSelectionID=ms.MultipleSelectionID          
  inner join SubmissionMaster sm  with(nolock) on sm.SubmissionID=stxn.SubmissionID          
  inner join PayRateTypeMaster ptm  with(nolock) on ptm.PayRateTypeID=sm.PayRateTypeID          
  inner join SubmissionByUser su  with(nolock) on su.submissionId=sm.SubmissionID          
  LEFT  JOIN SubmissionComment SC WITH (NOLOCK) ON SC.SubmissionID = SM.SubmissionID          
  inner join CandidateMaster cm with(nolock) on cm.CandidateID=s.CandidateID          
          
  inner join RequirementMaster rm with(nolock) on rm.RequirementID=s.RequirementID            
  left outer join RequirementLocation rl with(nolock) on rl.RequirementID=rm.RequirementID          
  left outer join Beta_vw_AddressDetail am with(nolock) on am.AddressID=rl.AddressID          
  left outer join JobTypeMaster jtm with(nolock) on rm.JobTypeID=jtm.JobTypeID          
  left outer join JobTitleMaster jtlm with(nolock) on jtlm.JobTitleID=rm.JobTitleID            
  left outer join RequirementDates rd with(nolock) on rd.RequirementID=rm.RequirementID          
  left outer join RequirementUserTxn rut with(nolock) on rm.RequirementID=rut.RequirementID          
  WHERE ss.SelectionID=@SelectionID          
   AND ss.CompanyID=@CompanyID          
             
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
              
          
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',@CandidateName)          
          
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',str(@RequirementID))          
    SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',@RequirementCode)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#',@RequirementJobTitle)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#',@RequirementJobType)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#',@RequirementContractType)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#',@RequirementDuration)          
    SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#',@RDCreatedDate)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',ltrim(rtrim(STR(@RequirementID))))          
          
    SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#',@RequirementOpenDate)          
    SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#',@RequirementAddress)          
          
    SET @EmailText=REPLACE(@EmailText,'#SubmissionBillRate#',@SubmissionBillRate + ' ' +@SubmissionPRTypeText )          
    SET @EmailText=REPLACE(@EmailText,'#SubmissionPayRate#',@SubmissionPayRate + ' ' +@SubmissionPRTypeText )          
              
    SET @EmailText=REPLACE(@EmailText,'#SubmissionStatus#',ISNULL(@SubmissionStatusText,'Under Review'))          
    SET @EmailText=REPLACE(@EmailText,'#Comments#',ISNULL(@Comments,'--'))          
              
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ isnull(@Ext,'--'))          
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,'--'))          
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,'--'))          
              
    SET @FinaleURL=@url +'TalentManagement/Stages/ViewSubmissionDetails?selid='+rtrim(ltrim(str(@SelectionID)))+ '&aid=3'       
    --SET @FinaleURL= @url +'/Stages/Submission/' + rtrim(ltrim(str(@SubmissionID))) + '?selid='+rtrim(ltrim(str(@SelectionID))) + '&cid='+ rtrim(ltrim(str(@CandidateID)))+ '&rid='+ rtrim(ltrim(str(@RequirementID)))+ '&aid=3' -- Nipul- 04-Sep-2019       
  
   
          
    SET @EmailText = Replace(@EmailText,'#SubmissionDetailUrl#',ISNULL(@FinaleURL,'--'))        
 SET @EmailText = Replace(@EmailText,'#CandidateComments#',ISNULL(@IntensityComment,''))         
          
    ----==============set subject based on resume status======================-          
    ----========set email to and cc based on resume status==================---          
    DECLARE @EmailTo VARCHAR(1000)=NULL          
    DECLARE @CC VARCHAR(1000)=NULL          
              
              
    --under review /ready for submission           
    -- TL/AM as EmailTo           
    -- RC in CC           
    --accepet/reject/holoff           
    --  RC in EmailTo          
    --  TL/AM in CC          
          
    --submitted           
    -- RC in EmailTo           
    -- TL/AM in CC          
          
          
    IF @SubmissionStatus in (5,6,7)          
     BEGIN          
      SET @EmailTo=@TLAMEmail          
      SET @CC=@TREmails          
      IF @CC is not null OR @CC<>''          
       BEGIN           
        SET @CC=@CC +';' +@LoginUserEmail + ';'+ISNULL(@DSDEmails,ISNULL(@DSDEmailsReplacement,''))          
       END          
     END          
    IF @SubmissionStatus in(1,2,3)          
     BEGIN          
      SET @EmailTo=@TREmails          
      SET @CC=@TLAMEmail          
      IF @CC is not null OR @CC<>''          
       BEGIN           
        SET @CC=@CC +';' +@LoginUserEmail + ';'+ISNULL(@DSDEmails,ISNULL(@DSDEmailsReplacement,''))          
       END          
     END          
              
          
    SET @RequirementCode =@SubmissionStatusText + ' Notification For ' + @RequirementCode          
                 
              
    DECLARE @ID INT=0          
              
    EXEC Beta_usp_IU_EmailNotificationToUser            
        @EmailTo,          
        NULL,          
        @CC,          
        @RequirementCode,          
        @EmailText,          
        @FromEmailID,          
        @UserID,          
        @CompanyID,                  
        @ID OUTPUT                  
          
    IF (@ID<>0)          
     BEGIN          
      UPDATE EmailNotificationToUser SET           
       RequirementID=@RequirementID          
       ,CandidateID=@CandidateID          
      WHERE EmailNotificationToUserID=@ID          
     --for cloud notification resume review on submission           
          
      DECLARE @Time DATETIME= GETDATE();          
      INSERT INTO [dbo].CloudNotification          
       (IsSend,          
        UserID,          
        CandidateID,          
        CandidateName,          
        RequirementID,          
        RequirementCode,          
        NotificationRequestDateTime,          
        NotificationID,          
        NotificationOpenUrl          
       )          
          
      SELECT 0,TeamLead,@CandidateID,@CandidateName,@RequirementID,@reqCode,GETDATE(),14,@FinaleURL          
       FROM RequirementUserTxn WITH(NOLOCK) WHERE RequirementID=@RequirementID          
      UNION ALL           
      SELECT 0,AccountManager,@CandidateID,@CandidateName,@RequirementID,@reqCode,GETDATE(),14,@FinaleURL          
       FROM RequirementUserTxn WITH(NOLOCK)  WHERE RequirementID=@RequirementID          
          
     --end of cloud notification          
          
          
          
     END          
   END            
             
  SET NOCOUNT OFF          
 END TRY          
          
 BEGIN CATCH          
  EXEC uspErrorHandling          
 END CATCH;          
END

GO

