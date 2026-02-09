
CREATE PROCEDURE [dbo].[Usp_ML_SendEmail_CandidateWiseJobMatch]    
---- =============================================    
---- Author: Sandip Patel    
---- Create date: 21-05-2025    
---- Description: Send Candidate wise Mached job to table for  notification mail.    
---- EXEC [Usp_ML_SendEmail_CandidateWiseJobMatch] @JobAlertMasterID = 34   
---- =============================================    
----Cahnge History    
----Sr.No        Name             Date                Reason                      Cahnge    
---- 1)     Sunil Jadhav        09 June 2025        CAB -11581                   Replaced JobAlertMAsterID with CandidateJobAlertID   
---- 1)     Sunil Jadhav        19 June 2025        CAB -11581                   made email sent section dynamic     
---  3)     Sunil Jadhav        31 Dec 2025         CAB -12292            Made 3 jobs to 5 Jobs in job alert email template And Added DE jobs too       
-- -- =============================================    
-- DECLARE    
@CandidateJobAlertID INT = 0  
AS    
     BEGIN    
         BEGIN TRY    
            SET NOCOUNT ON;    
            DECLARE @Min INT= 1,     
      @Max INT= 0,                 
      @JobMin INT= 1,             
      @JobMax INT= 1,                  
      @UserId INT = 1,                
      @TabId INT = 5,                 
      @SMSLink varchar (200)='',                 
      @TotalCount int = 0,                
      @NotificationId int = 0,                
      @datetime datetime,       
      @AlertName VARCHAR(100) = NULL,   
      @FromEmailID INT = ( SELECT Top 1 FromEmailID from FromEmailMaster WITH (NOLOCK) WHERE Email LIKE '%staffing@rangam.com%'),                 
      @EmailTo VARCHAR(MAX)=(Select Email From CandidateJobAlert WITH (NOLOCK) WHERE CandidateJobAlertID=@CandidateJobAlertID ),                 
      @EmailSubject VARCHAR(MAX)='Job Seeker Matching Jobs'    
       
       
   -- drop table #CandList   
    
     Select ROW_NUMBER() OVER(ORDER BY Cm.CandidateID) Srno, CM.CandidateID , CM.Email, CONCAT(CM.FirstNAme, ' ', CM.LastName) CandidateName, CM.FirstName       
   INTO #CandList    
     FROM CandidateJobAlert CJ  WITH(NOLOCK)    
    INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = CJ.CandidateID    
   WHERE CJ.CandidateJobAlertID = @CandidateJobAlertID    
    
    SELECT @AlertName = isnull(ja.AlertName ,'Job alert')               
     FROM CandidateJobAlert ja WITH (NOLOCK)                 
      INNER JOIN CandidateJobAlertFrequencyTxn f WITH (NOLOCK)              
     on ja.CandidateJobAlertID = f.CandidateJobAlertID                 
      WHERE  ja.CandidateJobAlertID = @CandidateJobAlertID    
    
                 
                       
   DECLARE @SiteUrl VARCHAR(200) = null;                 
      SELECT         
      @SiteUrl =         
    CASE         
     WHEN RIGHT(KeyValue, 1) = '/' THEN LEFT(KeyValue, LEN(KeyValue) - 1)        
     ELSE KeyValue        
    END        
     FROM AppConfig WITH(NOLOCK)        
     WHERE KeyText = 'TalentArbor.SiteUrl' AND ClientID IS NULL;               

DECLARE @TARequirementIDS VARCHAR (MAX)=(  
                  SELECT STRING_AGG(CAST(RequirementID AS VARCHAR(20)), ',') AS RequirementIDs
					FROM
					(
						SELECT JTxn.RequirementID,
								JTxn.CreatedDate
						FROM JobAlertTxn JTxn WITH (NOLOCK)
						INNER JOIN CandidateJobAlert JMst WITH (NOLOCK)
							ON JTxn.CandidateJobAlertID = JMst.CandidateJobAlertID
						WHERE JMst.CandidateJobAlertID = @CandidateJobAlertID
							AND (JTxn.RequirementSourceID <> 3 OR JTxn.RequirementSourceID IS NULL)
					) X
					 );

IF OBJECT_ID('tempdb..#TARequirements') IS NOT NULL  
        DROP TABLE #TARequirements;  
  
CREATE TABLE #TARequirements (ID INT IDENTITY (1,1) PRIMARY KEY ,  
 JobTitleText VARCHAR (350),  
 JobTypeText VARCHAR (120),  
 RemoteOptionType NVARCHAR (100),  
 RequirementDuration VARCHAR (120),  
 RequirementID INT ,  
 DepartmentName VARCHAR (250),  
 ClientName VARCHAR (500),  
 Location NVARCHAR (600),  
 CreatedDate DATETIME ,  
 ClientID INT ,             
 TalentChannelID INT   
 )  
  IF @TARequirementIDS IS NOT NULL OR @TARequirementIDS <>''
  BEGIN
  INSERT INTO #TARequirements(JobTitleText, JobTypeText,RemoteOptionType,RequirementDuration,RequirementID,  
          DepartmentName,ClientName,Location,CreatedDate,ClientID,             
          TalentChannelID) 
 SELECT 
            JT.JobTitleText,
            JTM.JobTypeText,
            OTM.DisplayCaption AS RemoteOptionType,
            RM.RequirementDuration,
            RM.RequirementID,
            DM.DepartmentName,
            CM.ClientName,
            vw_Add.BaseAddress AS Location,
            RM.CreatedDate,
            CM.ClientID,           
            linked.TalentChannelID
        FROM [dbo].RequirementMaster RM WITH (NOLOCK) 
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID 
        LEFT JOIN [dbo].JobTitleMaster JT WITH (NOLOCK) 
                ON JT.JobTitleID = RM.JobTitleID      
        LEFT JOIN [dbo].JobTypeMaster JTM WITH (NOLOCK) 
                ON JTM.JobTypeID = RM.JobTypeID      
        LEFT JOIN [dbo].RemoteOptionTypeMaster OTM WITH (NOLOCK) 
                ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID      
        LEFT JOIN [dbo].DepartmentMaster DM WITH (NOLOCK) 
                ON DM.DepartmentID = RM.DepartmentID      
        LEFT JOIN [dbo].ClientMaster CM WITH (NOLOCK) 
                ON CM.ClientID = RM.ClientID      
        LEFT JOIN [dbo].RequirementLocation RL WITH (NOLOCK) 
                ON RL.RequirementID = RM.RequirementID      
        LEFT JOIN [dbo].AddressMaster AM WITH (NOLOCK) 
                ON RL.AddressID = AM.AddressID      
        LEFT JOIN [dbo].vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
                ON vw_Add.AddressID = AM.AddressID 
        LEFT JOIN [dbo].LinkedServerMaster linked WITH (NOLOCK) 
                ON linked.CompanyID = RM.CompanyID
        WHERE RM.RequirementID IN (Select VALUE FROM STRING_SPLIT (@TARequirementIDS,','))
		AND RST.StatusID IN (1,6,10,11)

  END
  
  DECLARE @tblCandidateJobs AS TABLE                            
    (                        
    ID INT IDENTITY(1, 1),             
    JobTitleText NVARCHAR(500),                            
    JobTypeText VARCHAR(100),                          
    RemoteOptionType VARCHAR(100),                            
    RequirementDuration VARCHAR(100),         
    RequirementID  INT,                            
    DepartmentName VARCHAR(100),                            
    ClientName VARCHAR(100),              
    Location VARCHAR(100),                            
    CreatedDate DateTime,                            
    ClientID INT,           
    TalentChannelID INT,           
    TotalCount INT    
 );                 
   
    INSERT INTO @tblCandidateJobs                            
     (                             
      JobTitleText,                            
      JobTypeText,                            
      RemoteOptionType,                            
      RequirementDuration,                            
      RequirementID,                            
      DepartmentName,                            
      ClientName,                            
      Location,                            
      CreatedDate,                            
      ClientID,           
      TalentChannelID           
     )                 
   select                        
      TA.JobTitleText                        
     ,TA.JobTypeText                        
     ,TA.RemoteOptionType                        
     ,TA.RequirementDuration                        
     ,TA.RequirementID                        
     ,TA.DepartmentName                        
     ,TA.ClientName                        
     ,TA.Location                        
     ,TA.CreatedDate                         
     ,TA.ClientID             
     ,TA.TalentChannelID                                     
      from #TARequirements TA                            
     ;    

DECLARE @JCRequirementIDS VARCHAR (MAX)=(  
                       SELECT STRING_AGG(CAST(RequirementID AS VARCHAR(20)), ',') AS RequirementIDs
					FROM
					(
						SELECT JTxn.RequirementID,
								JTxn.CreatedDate
						FROM JobAlertTxn JTxn WITH (NOLOCK)
						INNER JOIN CandidateJobAlert JMst WITH (NOLOCK)
							ON JTxn.CandidateJobAlertID = JMst.CandidateJobAlertID
						WHERE JMst.CandidateJobAlertID = @CandidateJobAlertID
							AND JTxn.RequirementSourceID = 3 
					) X
					 );

IF OBJECT_ID('tempdb..#JCRequirements') IS NOT NULL  
        DROP TABLE #JCRequirements;  
  
CREATE TABLE #JCRequirements (ID INT IDENTITY (1,1) PRIMARY KEY ,  
 JobTitleText VARCHAR (200),  
 JobTypeText VARCHAR (120),  
 RemoteOptionType NVARCHAR (100),  
 RequirementDuration VARCHAR (120),  
 RequirementID INT ,  
 DepartmentName VARCHAR (250),  
 ClientName VARCHAR (500),  
 Location NVARCHAR (600),  
 CreatedDate DATETIME ,  
 ClientID INT ,             
 TalentChannelID INT   
 )  

 IF @JCRequirementIDS IS NOT NULL OR @JCRequirementIDS<>''
 BEGIN
 INSERT INTO #JCRequirements(JobTitleText, JobTypeText,RemoteOptionType,RequirementDuration,RequirementID,  
          DepartmentName,ClientName,Location,CreatedDate,ClientID,             
          TalentChannelID) 
EXEC [DBO].[USP_SC_JobSeeker_Get_JobAlertJobCollectionResult]@JCRequirementIDS=@JCRequirementIDS
END

;WITH CTE2 AS    
    (    
        SELECT     
            JC.JobTitleText,    
            NULL AS JobTypeText,    
            NULL AS RemoteOptionType,    
            NULL AS RequirementDuration,    
            JC.RequirementID,    
            NULL AS DepartmentName,    
            JC.ClientName,    
            JC.Location,    
            JC.CreatedDate,    
            JC.ClientID,                       
            0 AS TalentChannelID--DE Jobs     
        FROM JobAlertTxn JTJ WITH (NOLOCK)    
        INNER JOIN CandidateJobAlert CJA  WITH (NOLOCK) ON JTJ.CandidateJobAlertID = CJA.CandidateJobAlertID    
        INNER JOIN #JCRequirements JC On JC.RequirementID=JTJ.RequirementID     
                     AND JTJ.RequirementSourceID = 3     
        WHERE JTJ.CandidateJobAlertID = @CandidateJobAlertID    
       )    
    
   INSERT INTO @tblCandidateJobs                            
     (                             
      JobTitleText,                            
      JobTypeText,                            
      RemoteOptionType,                            
      RequirementDuration,                            
      RequirementID,                            
      DepartmentName,                            
      ClientName,                            
      Location,                            
      CreatedDate,                            
      ClientID,           
      TalentChannelID    
   )      
    SELECT     
        JobTitleText, JobTypeText, RemoteOptionType, RequirementDuration,    
        RequirementID, DepartmentName, ClientName, Location, CreatedDate,    
        ClientID, TalentChannelID    
    FROM CTE2   

 
    Select @TotalCount = (SELECT Count (1) from @tblCandidateJobs )  
           
                     
    BEGIN                 
     DECLARE @EmailToCandidateID INT= 0;                 
     DECLARE @EmailBodyReplace NVARCHAR(MAX)=NULL                 
     DECLARE @EmailBody NVARCHAR(MAX)=NULL                 
     DECLARE @TableHTML VARCHAR(MAX)='';                 
     SELECT @EmailBody = ViewContent from ViewMaster WITH(NOLOCK) Where ViewName = 'Job Seeker Matching Jobs'   --AND TenantMasterId=11                  
     SET @EmailBodyReplace =@EmailBody                 
                         
     DECLARE @tblJobs AS TABLE                 
     (ID INT IDENTITY(1, 1),             
     RequirementID int,              
     JobTitleText VARCHAR(100),               
     ClientID int,             
     Location VARCHAR(100),                 
     RemoteOptionType VARCHAR(100),                 
     Duration VARCHAR(100),                 
     JobTypeText VARCHAR(100),                 
     DepartmentName VARCHAR(100));             
             
     Insert into @tblJobs             
     (RequirementID,             
     JobTitleText,             
     ClientID,               
     Location,                 
     RemoteOptionType ,                 
     Duration,                 
     JobTypeText,                 
     DepartmentName)             
     select Top 5              
     RequirementID,             
     JobTitleText,             
     ClientID,             
     Location,                 
     RemoteOptionType ,                 
     RequirementDuration,                 
     JobTypeText,                 
     DepartmentName              
     from @tblCandidateJobs               
             
                
     select @JobMax = count(1) from @tblJobs             
             
     Declare @tempRequirementID int=0;             
     Declare @tempClientID int=0;              
     Declare @tempJobTitleText VARCHAR(100) =null;               
     Declare @tempLocation VARCHAR(100) =null;                
     Declare @tempRemoteOptionType VARCHAR(100)=null;                   
     Declare @tempDuration VARCHAR(100)=null;                   
     Declare @tempJobTypeText VARCHAR(100)=null;                   
     Declare @tempDepartmentName VARCHAR(100)=null;               
     Declare @row1 VARCHAR(MAX) = null;             
     Declare @row2 VARCHAR(MAX) = null;              
     Declare @row3 VARCHAR(MAX) = null;                
                 
     WHILE @JobMin <= @JobMax                 
       BEGIN                
                   
      Select              
      @tempRequirementID =RequirementID,             
      @tempClientID =ClientID,             
      @tempJobTitleText =JobTitleText,             
      @tempLocation =Location,             
      @tempRemoteOptionType = RemoteOptionType,             
      @tempDuration = Duration,             
      @tempJobTypeText = JobTypeText,             
      @tempDepartmentName = DepartmentName              
      from @tblJobs where ID = @JobMin;             
                   
      select @row1 = ISNULL(@tempLocation,'')+ISNULL(+' ('+@tempRemoteOptionType+')','');             
      select @row2 = ISNULL(@tempDuration+', ','')+ISNULL(@tempJobTypeText,'');             
      select @row3 = ISNULL(@tempDepartmentName,'')             
              
      SELECT @TableHTML = @TableHTML +'<tr><td colspan="2">'+              
       '<a style="text-decoration: none;" href="'+@SiteUrl+'/JobSeekerJobs/JobDetails?rid='+LTRIM(RTRIM(STR(@tempRequirementID)))+            
       '&clientid='+LTRIM(RTRIM(STR(@tempClientID)))+'">                 
      <h3 style="color:#0C61E7;font-size:20px; margin-bottom:2px;font-weight: 600;">'+ISNULL(@tempJobTitleText,'')+'</h3>               
      </a>'+'<p style="margin-bottom: 10px;margin-top: 2px;">'             
      IF(@row1 != '')             
      BEGIN             
       select @TableHTML =  @TableHTML +'<img src="'+@SiteUrl+'/mail-images/location-icon-grey.png" />&nbsp;'+@row1+'<br />'              
      END             
      IF(@row2 != '')             
      BEGIN             
       select @TableHTML =  @TableHTML +'<img src="'+@SiteUrl+'/mail-images/timer-icon-grey.png"/>&nbsp;'+@row2+' <br />'               
      END             
      IF(@row3 != '')             
      BEGIN             
       select @TableHTML =  @TableHTML + '<img src="'+@SiteUrl+'/mail-images/technology-icon-grey.png"/>&nbsp;'+@row3+'<br/></p></td></tr>'              
      END              
      SET @JobMin = @JobMin + 1;                 
      END               
             
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#SiteUrl#', ISNULL(@SiteUrl,''));                
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobsTable#',@TableHTML);                 
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlertJobs#',                 
      ISNULL(@SiteUrl+'/login?ReturnUrl=/job-seeker/jobs?tabid='+Ltrim(Rtrim(str(@TabId)))+'%26id='+                 
      Ltrim(Rtrim(str(@CandidateJobAlertID))),''));                 
     --SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlertJobs#', ISNULL(@SiteUrl+'/login?ReturnUrl=/JobSeeker/SearchJob',''));                 
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlert#', ISNULL(@AlertName,''));                 
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#LoginLink#',ISNULL(@SiteUrl+'/login',''));                 
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#NOofJobs#',ISNULL(@TotalCount,''));                 
     SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CommunicationPrefernceLink#',ISNULL(@SiteUrl+'/login?ReturnUrl=/job-seeker/settings',''));                              
                    
              
    SELECT @EmailBodyReplace AS EmailBodyReplace   
   
 SET  @UserID  =(Select UserID from USERMaster WITH (NOLOCK) WHERE UserEmail Like '%AiTeam@Rangam.com%')  
  
     INSERT INTO dbo.EmailToCandidate                 
      (FromEmailID,                 
      EmailTo,                 
      EmailSubject,                 
      EmailBody,                 
      EmailSentDate,                 
      EmailSentTypeID,                 
      UserTypeID,                 
      UserID)  --'deepali@rangam.com;sandip@rangam.com;himanshusagar@rangam.com'               
     VALUES                 
      (@FromEmailID,                  
       @EmailTo,                       
       @EmailSubject,                 
       @EmailBodyReplace,               
       GETDATE(),                 
       4,                  
       1,                            
       @UserID);              
             
     DECLARE @EmailToCandID int  = 0              
     Set  @EmailToCandID =  IDENT_CURRENT('EmailToCandidate')              
     IF @EmailToCandID > 0              
     BEGIN             
      EXEC Beta_usp_IU_Replica_EmailToCandidate @EmailToCandID             
     END             
             
    END    
     
             SET NOCOUNT OFF;   
    DROP table #CandList  
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
    END;

GO

