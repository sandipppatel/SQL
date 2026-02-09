    
  CREATE PROCEDURE [dbo].[Beta_usp_Insert_Submission_Followup_Notification_ToUser]       
/*      
Author  : HARESH KYADA      
Created On : 09/03/2021      
Desc : submisison followup email to accountmanager      
Parameters : EXEC  [dbo].[Beta_usp_Insert_Submission_Followup_Notification_ToUser] 10939224,1081,1              
*/      
@SubmissionID INT = 0       
,@UserID INT=0      
,@CompanyID TINYINT=0        
AS      
BEGIN      
 BEGIN TRY      
  SET NOCOUNT ON      
   DECLARE @ID INT= 0;       
       
      
  DECLARE @EmailBody NVARCHAR(max)=NULL      
      
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/InternalSubmissionNotification.cshtml'      
   --AND CompanyID=@CompanyID      
        
  DECLARE @FromEmailID INT=0      
  DECLARE @Ext VARCHAR(5)=NULL      
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL      
  DECLARE @CurrentUserName VARCHAR(50)=''      
  DECLARE @LoginUserEmail VARCHAR(50)=''      
      
  SELECT @Ext=ISNULL(Extension,''),      
   @FromEmailID=FM.FromEmailID,      
   @CurrentUserEmail=FM.Email,      
   @CurrentUserName=UM.DisplayUserName       
   ,@LoginUserEmail=um.UserEmail      
  FROM UserMaster UM WITH(NOLOCK)      
  INNER JOIN usercompanyTxn ut with(nolock)      
   ON ut.userID=um.userID      
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)      
   ON FM.FromEmailID=ut.FromEmailID AND FM.IsActive=1      
   
   WHERE UM.UserID=@UserID AND ut.CompanyID=@CompanyID      
      
  DECLARE @TLAMEmail VARCHAR(2000)=NULL      
  DECLARE @TREmails VARCHAR(2000)=NULL      
  DECLARE @CandidateName VARCHAR(150)=NULL      
  DECLARE @RequirementCode VARCHAR(500)=NULL      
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
  DECLARE @SelectionID INT = 0       
  DECLARE @ClientName VARCHAR(100)=NULL      
  DECLARE @DSDEmails VARCHAR(2000)=NULL       
  DECLARE @DSDEmailsReplacement Varchar(200) = NULL --Sweta Rana -- Added when DSD Emails is null value will be replaced from Key      
      
  SELECT @url=KeyValue from AppConfig where KeyText='TalentArbor.SiteURL' --AND CompanyID=@CompanyID      
      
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
   ,@SubmissionBillRate=ISNULL(sm.BillRateFromClient,0)      
   ,@SubmissionPRTypeText=ISNULL(ptm.PayRateTypeText,'--')      
   ,@SubmissionPayRate=ISNULL(sm.PayRateToCandidate,0)      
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
        INNER JOIN usercompanyTxn ut with(nolock)      
			ON ut.userID=um.userID    
		WHERE um.IsActive = 1      
          AND ut.CompanyID = @CompanyID      
          AND Um.UserID = SU.UserID      
        UNION ALL      
        SELECT um.UserID,      
           um.UserEmail AS Emails,      
           um.RoleID      
        FROM UserMaster UM WITH (NOLOCK)      
         INNER JOIN RequirementAssignTxn assign WITH (NOLOCK) ON UM.UserID = assign.UserID      
         INNER JOIN RequirementUserTxn TLAM WITH (NOLOCK) ON TLAM.RequirementID = assign.RequirementID   INNER JOIN usercompanyTxn ut with(nolock)      
				ON ut.userID=um.userID    
		
          
        WHERE um.IsActive = 1      
          AND ut.CompanyID = @CompanyID       
          AND assign.RequirementID = s.RequirementID      
          AND assign.IsRequirementAssignedActive = 1      
        ) users      
        FOR XML PATH('')      
        ), 1, 1, ''))      
   ,@TLAMEmail=(SELECT + STUFF((      
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)      
    INNER JOIN RequirementUserTxn TLAM WITH(NOLOCK)      
     ON TLAM.RequirementID=rm.RequirementID       
    LEFT JOIN (      
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK)
	   INNER JOIN usercompanyTxn ut with(nolock)      
				ON ut.userID=um.userID   
       WHERE um.IsActive=1 AND ut.CompanyID=@CompanyID       
      )users ON users.UserID=TLAM.AccountManager             
    WHERE rm.RequirementID=s.RequirementID       
    FOR XML PATH('')),1,1,''))      
      
    ,@DSDEmails=(SELECT STUFF((      
      SELECT ';'+ Emails FROM RequirementMaster RM WITH (NOLOCK)      
     INNER JOIN RequirementUserTxn DSD WITH(NOLOCK)      
      ON DSD.RequirementID=rm.RequirementID      
       
    LEFT JOIN (      
       SELECT um.UserID,um.UserEmail AS Emails,um.RoleID FROM  UserMaster UM WITH(NOLOCK) 
	   INNER JOIN usercompanyTxn ut with(nolock)      
				ON ut.userID=um.userID  
       WHERE um.IsActive=1 AND ut.CompanyID=@CompanyID             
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
     ,@SubmissionID = sm.SubmissionID,      
     @ClientName=Client.ClientName      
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
   inner join ClientMaster Client with(nolock) on client.ClientID=rm.ClientID      
   left outer join RequirementLocation rl with(nolock) on rl.RequirementID=rm.RequirementID      
   left outer join Beta_vw_AddressDetail am with(nolock) on am.AddressID=rl.AddressID      
   left outer join JobTypeMaster jtm with(nolock) on rm.JobTypeID=jtm.JobTypeID      
   left outer join JobTitleMaster jtlm with(nolock) on jtlm.JobTitleID=rm.JobTitleID        
   left outer join RequirementDates rd with(nolock) on rd.RequirementID=rm.RequirementID      
   left outer join RequirementUserTxn rut with(nolock) on rm.RequirementID=rut.RequirementID      
  WHERE sm.SubmissionID=@SubmissionID      
   AND ss.CompanyID=@CompanyID      
         
  IF(@EmailBody IS NOT NULL )      
   BEGIN      
    declare @reqCode varchar(50)      
    declare @EmailText Nvarchar(max)      
          
    set @EmailText=@EmailBody      
          
    DECLARE @FinaleURL VARCHAR(500)      
           
    SET @EmailText = Replace(@EmailText,'#SourceProsReqURL#',@url +'TalentManagement/Requirement/Details/'+rtrim(ltrim(str(@RequirementID))));          
          
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))      
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',str(@RequirementID))      
      
    SET @EmailText=REPLACE(@EmailText,'#RequirementCode#',@RequirementCode)      
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobTitle#',@RequirementJobTitle)      
    SET @EmailText=REPLACE(@EmailText,'#RequirementJobType#',@RequirementJobType)      
    SET @EmailText=REPLACE(@EmailText,'#RequirementContractType#',@RequirementContractType)      
    SET @EmailText=REPLACE(@EmailText,'#RequirementDuration#',@RequirementDuration)      
    SET @EmailText=REPLACE(@EmailText,'#RDCreatedDate#',@RDCreatedDate)      
    SET @EmailText=REPLACE(@EmailText,'#RequirementID#',ltrim(rtrim(STR(@RequirementID))))      
          
          
      
    SET @EmailText=REPLACE(@EmailText,'#RequirementOpenDate#',ISNULL(@RequirementOpenDate,''))      
    SET @EmailText=REPLACE(@EmailText,'#RequirementAddress#',ISNULL(@RequirementAddress,''))      
      
    SET @EmailText=REPLACE(@EmailText,'#SubmissionBillRate#',@SubmissionBillRate + ' ' +@SubmissionPRTypeText )      
    SET @EmailText=REPLACE(@EmailText,'#SubmissionPayRate#',@SubmissionPayRate + ' ' +@SubmissionPRTypeText )      
          
    SET @EmailText=REPLACE(@EmailText,'#SubmissionStatus#',ISNULL(@SubmissionStatusText,'Under Review'))      
    SET @EmailText=REPLACE(@EmailText,'#Comments#',ISNULL(@Comments,'--'))      
          
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ isnull(@Ext,'--'))      
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,'--'))      
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,'--'))      
          
    SET @FinaleURL=@url +'TalentManagement/Stages/ViewSubmissionDetails?selid='+rtrim(ltrim(str(@SelectionID)))       
    SET @EmailText = Replace(@EmailText,'#SubmissionDetailUrl#',ISNULL(@FinaleURL,'--'))      
      
    ----========set email to and cc based on resume status==================---      
          
    DECLARE @CC VARCHAR(1000)=NULL          
    SET @CC=@TREmails      
          
    IF @CC IS NOT NULL OR @CC<>''      
     BEGIN       
      SET @CC=@CC +';'+ISNULL(@DSDEmails,@DSDEmailsReplacement)      
     END      
          
    SET @RequirementCode ='Candidate follow up :: '+ @CandidateName +' :: Client name :: '+@ClientName +' :: Req. code ::' + @RequirementCode      
           
          
    DECLARE @ReportingEmail VARCHAR(1000)=NULL      
      
      
    ;WITH NameTree AS (      
       SELECT UserID,ParentUserID      
       FROM UserReportAuthority WITH(NOLOCK)      
       WHERE userID = @userID -- this is the starting point you want in your recursion      
       UNION ALL      
       SELECT c.UserID,c.ParentUserID      
       FROM UserReportAuthority c      
      JOIN NameTree p ON p.ParentUserID = c.UserID  -- this is the recursion       
    )       
    SELECT @ReportingEmail=STUFF((      
     SELECT ';' + UM.UserEmail FROM UserMaster UM WITH(NOLOCK)      
     INNER JOIN NameTree  tc ON tc.userID=UM.userID      
     AND um.userID  NOT IN( SELECT UserID FROM Userroles UR WITH(NOLOCK) WHERE UR.RoleID =38) --super admin role to to reduce email for top level management      
     AND UM.UserID<>@UserID      
     FOR XML PATH('')      
     ), 1, 1, '')      
        
    IF(LEN(@TLAMEmail)>0)      
     BEGIN      
      SET @TLAMEmail=@TLAMEmail+';'+ISNULL(@ReportingEmail,'')      
     END      
      
      
    SELECT       
     EmailSentTypeID=1,      
     CandidateID=@CandidateID,      
     RequirementID=@RequirementID,      
     EmailTo=@TLAMEmail,      
     BCCTo=NULL,      
     CCTo=@CC,      
     EmailSubject=@RequirementCode,      
     EmailBody=@EmailText,      
     FromEmailID=@FromEmailID,      
     FromEmail=@CurrentUserEmail,      
     UserID=@UserID,      
     CompanyID=@CompanyID      
          
                
    SELECT SR.ResumeID as EmailToCandidateAttachmentID,FileName as AttachmentName,FileContent as AttachedDocument      
     ,FileExtension as DocumentExtension      
     ,FileType as DocumentType      
     ,GETDATE() as CreatedModifiedDate      
     ,CompanyID      
     FROM SubmissionResume SR WITH(NOLOCK)      
     INNER JOIN SubmissionResumeTxn SRT WITH(NOLOCK)      
      ON SRT.ResumeID=SR.ResumeID      
     WHERE SRT.SubmissionID=@SubmissionID      
           
           
          
    --UPDATE EmailNotificationToUser SET       
    -- RequirementID=@RequirementID      
    -- ,CandidateID=@CandidateID      
    --WHERE EmailNotificationToUserID=@ID      
      
    --INSERT INTO EmailToNotificationAttachment(      
    -- EmailNotificationToUserID      
    -- ,AttachmentName      
    -- ,AttachedDocument      
    -- ,DocumentExtension      
    -- ,DocumentType      
    -- ,CreatedModifiedDate      
    -- ,CompanyID      
    --)      
    --SELECT top 1  @ID,FileName,FileContent,FileExtension,FileType,GETDATE(),CompanyID      
    -- FROM SubmissionResume WITH(NOLOCK) WHERE CandidateID=@CandidateID      
    -- ORDER BY ModifiedDate DESC          
   END        
  SELECT @ID      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

