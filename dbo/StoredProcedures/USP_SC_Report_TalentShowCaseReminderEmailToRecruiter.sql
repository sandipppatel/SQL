CREATE PROCEDURE [dbo].[USP_SC_Report_TalentShowCaseReminderEmailToRecruiter]        
/*--------------------------------------------------------------------------        
-- =============================================      
-- Author:  Vishakha Thorave     
-- Create date: 24 July 2025      
-- Description: To send reminder email to Recuiter    
-- EXEC  [dbo].[USP_SC_Report_TalentShowCaseReminderEmailToRecruiter]     
-- =============================================       
------------------------------------------------------------------------------*/             
AS          
BEGIN          
    BEGIN TRY          
          
   DECLARE @Min INT= 1, @Max INT= 0;     
  -- Create the temporary table with an auto-incrementing ID column    
  CREATE TABLE #SearchCandidates (    
   ID INT IDENTITY(1,1) PRIMARY KEY,  -- Auto-incrementing ID    
   CandidateID INT,    
   CandidateName NVARCHAR(255),    
   UserID INT,    
   RecruiterName NVARCHAR(255),    
   RecruiterEmail  NVARCHAR(255)    
  );    
    
  -- Insert data into the temporary table    
  INSERT INTO #SearchCandidates (CandidateID, CandidateName, UserID, RecruiterName, RecruiterEmail)    
  SELECT top 2    
   cm.CandidateID,    
   cm.CandidateName,    
   U.UserID,    
   U.DisplayUserName AS RecruiterName,    
   U.UserEmail RecruiterEmail    
  FROM     
   vw_CandidateBasicDetail cm    
  INNER JOIN     
   CandidateFlag CF WITH (NOLOCK)    
   ON CF.CandidateID = cm.CandidateID     
   AND CF.FlagID = 27  -- TalentShowcaseFlag    
  INNER JOIN     
   UserMaster U WITH (NOLOCK)    
   ON CF.UserID = U.UserID    
  LEFT JOIN     
   vw_submission s WITH (NOLOCK)    
   ON s.CandidateID = cm.CandidateID     
   AND s.ActionTakenDate >= DATEADD(DAY, -30, CF.CreatedDate)    
   WHERE     
  s.CandidateID IS NULL;    
    
 -- Select data from the temporary table    
  SELECT * FROM #SearchCandidates;    
  SELECT @Max=COUNT(1) FROM #SearchCandidates      
    
  DECLARE @EmailBody VARCHAR(MAX)=NULL;    
  DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL;    
  DECLARE @SiteUrl VARCHAR(200) = null;                     
     SELECT             
     @SiteUrl =             
   CASE             
    WHEN RIGHT(KeyValue, 1) = '/' THEN LEFT(KeyValue, LEN(KeyValue) - 1)            
    ELSE KeyValue            
   END            
    FROM AppConfig WITH(NOLOCK)            
    WHERE KeyText = 'TalentArbor.SiteUrl' AND ClientID IS NULL;       
    
  WHILE @Min <= @Max                     
  BEGIN     
  DECLARE                   
  @CandidateID INT = 0,                     
  @candidateName VARCHAR(100) = NULL,                     
  @UserID INT = 0,                     
  @RecruiterName VARCHAR(100) = NULL,     
  @RecruiterEmail VARCHAR(255) = NULL;    
      
  SELECT     
   @CandidateID = CandidateID,    
   @CandidateName = CandidateName,    
   @UserID = UserID,    
   @RecruiterName = RecruiterName,    
   @RecruiterEmail = RecruiterEmail    
  FROM #SearchCandidates    
  WHERE ID = @Min;    
    
  select @EmailBody = Body from TenantTemplateTxn where  title = 'First Reminder Email to Recruiter'                       
                   
  SET @EmailBodyReplace = @EmailBody    
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateName#', ISNULL(@CandidateName,''));                    
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#RecruiterName#',@RecruiterName);     
        SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateHistoryLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/SubmittedJobs/'+Ltrim(Rtrim(str(@CandidateID))),''));     
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateDetailLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/GetTalentShowCaseHistory/'+Ltrim(Rtrim(str(@CandidateID))),''));     
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateConnectLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/SendConnectEmailtoCandidate/'+Ltrim(Rtrim(str(@CandidateID))),''));    
      
  select @EmailBodyReplace    
  INSERT INTO dbo.EmailToCandidate                     
    (FromEmailID,                     
    EmailTo,                     
    EmailSubject,                     
    EmailBody,                     
    EmailSentDate,                     
    EmailSentTypeID,                     
    UserTypeID,                     
    UserID)                     
   VALUES                     
    (1,                      
    @RecruiterEmail,                 
    'Reminder: 30 Days with No Submissions for TalentShowcase Candidate',                     
    @EmailBodyReplace,                   
    GETDATE(),                     
    4,                      
    2,                                
    1);                  
                 
     DECLARE @EmailToCandID int  = 0                  
     Set  @EmailToCandID =  IDENT_CURRENT('EmailToCandidate')                  
     IF @EmailToCandID > 0                  
     BEGIN                 
      EXEC Beta_usp_IU_Replica_EmailToCandidate @EmailToCandID                 
     END        
    
   SET @Min = @Min + 1;       
  End    
    
  delete from #SearchCandidates;    
    
  --Second Reminder email To Recruiter    
  INSERT INTO #SearchCandidates (CandidateID, CandidateName, UserID, RecruiterName, RecruiterEmail)    
  SELECT top 2    
   cm.CandidateID,    
   cm.CandidateName,    
   U.UserID,    
   U.DisplayUserName AS RecruiterName,    
   U.UserEmail RecruiterEmail    
  FROM     
   vw_CandidateBasicDetail cm    
  INNER JOIN     
   CandidateFlag CF WITH (NOLOCK)    
   ON CF.CandidateID = cm.CandidateID     
   AND CF.FlagID = 27  -- TalentShowcaseFlag    
  INNER JOIN     
   UserMaster U WITH (NOLOCK)    
   ON CF.UserID = U.UserID    
  LEFT JOIN     
   vw_submission s WITH (NOLOCK)    
   ON s.CandidateID = cm.CandidateID     
   AND s.ActionTakenDate >= DATEADD(DAY, -60, CF.CreatedDate)    
   WHERE     
  s.CandidateID IS NULL;    
    
  SELECT * FROM #SearchCandidates;    
  SELECT @Max=COUNT(1) FROM #SearchCandidates    
    
  DECLARE  @ReportingtoRecruiter VARCHAR(255) = NULL;   
  
  
    
  WHILE @Min <= @Max                     
  BEGIN       
  SELECT     
   @CandidateID = CandidateID,    
   @CandidateName = CandidateName,    
   @UserID = UserID,    
   @RecruiterName = RecruiterName,    
   @RecruiterEmail = RecruiterEmail    
  FROM #SearchCandidates    
  WHERE ID = @Min;    
  
 select @ReportingtoRecruiter = U.UserEmail   
 from UserReportAuthority A  
 Inner join UserMaster U WITH (NOLOCK)   
 on U.UserID =A.ParentUserID  
 Where A.UserID= @UserID ;  
    
  select @EmailBody = Body from TenantTemplateTxn where  title = 'Second Reminder Email to Recruiter'                       
                   
  SET @EmailBodyReplace = @EmailBody    
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateName#', ISNULL(@CandidateName,''));                    
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#RecruiterName#',@RecruiterName);     
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateHistoryLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/SubmittedJobs/'+Ltrim(Rtrim(str(@CandidateID))),''));     
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateDetailLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/GetTalentShowCaseHistory/'+Ltrim(Rtrim(str(@CandidateID))),''));     
  SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CandidateConnectLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/TalentManagement/Candidate/SendConnectEmailtoCandidate/'+Ltrim(Rtrim(str(@CandidateID))),''));    
      
  --email to Recruiter  
  INSERT INTO dbo.EmailToCandidate                     
    (FromEmailID,                     
    EmailTo,                     
    EmailSubject,                     
    EmailBody,                     
    EmailSentDate,                     
    EmailSentTypeID,                     
    UserTypeID,                     
    UserID)                     
   VALUES                     
    (1,                      
    @RecruiterEmail,                 
    'Action Required: Candidate Removed from TalentShowcase After 60 Days with No Submissions',                     
    @EmailBodyReplace,                   
    GETDATE(),                     
    4,                      
    2,                                
    1);                  
                            
   Set  @EmailToCandID =  IDENT_CURRENT('EmailToCandidate')                  
   IF @EmailToCandID > 0                  
   BEGIN                 
    EXEC Beta_usp_IU_Replica_EmailToCandidate @EmailToCandID                 
   END       
     
   --email to Recruiter reporting to  
    INSERT INTO dbo.EmailToCandidate                     
    (FromEmailID,                     
    EmailTo,                     
    EmailSubject,                     
    EmailBody,                     
    EmailSentDate,                     
    EmailSentTypeID,                     
    UserTypeID,                     
    UserID)                     
   VALUES                     
    (1,                      
    @ReportingtoRecruiter,                 
    'Action Required: Candidate Removed from TalentShowcase After 60 Days with No Submissions',                     
    @EmailBodyReplace,                   
    GETDATE(),                     
    4,                      
    2,                                
    1);                  
                            
   Set  @EmailToCandID =  IDENT_CURRENT('EmailToCandidate')                  
   IF @EmailToCandID > 0                  
   BEGIN                 
    EXEC Beta_usp_IU_Replica_EmailToCandidate @EmailToCandID                 
   END  
    
   SET @Min = @Min + 1;       
  End    
  
 DELETE CF  
 FROM #SearchCandidates SC  
 INNER JOIN CandidateFlag CF   
  ON SC.CandidateID = CF.CandidateID   
 AND CF.FlagID = 27;  
  
  drop table #SearchCandidates;    
        SET NOCOUNT OFF;          
    END TRY          
    BEGIN CATCH          
        EXECUTE uspErrorHandling ;          
    END CATCH          
END

GO

