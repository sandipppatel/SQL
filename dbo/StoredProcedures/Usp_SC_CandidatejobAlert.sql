          
CREATE PROCEDURE[dbo].[Usp_SC_CandidatejobAlert]               
-- =======================================================               
-- Author  : Vishakha Thorave               
-- Create date : 10 April 2023               
-- Description : Candidate Job Alerts               
-- exec Usp_SC_CandidatejobAlert  
------------------------------------------------------  
--- Update History  
--- 1  Vishakha Thorave   24/06/2025  Added the check for unsubscribe flag  
-- =======================================================               
 -- Add the parameters for the stored procedure here               
AS               
BEGIN                
 BEGIN TRY               
       SET NOCOUNT ON;               
                        
     DECLARE @Min INT= 1, @Max INT= 0;               
     DECLARE @JobMin INT= 1;           
  DECLARE @JobMax INT= 1;                
     DECLARE @UserId INT = 1; --autoUser               
     DECLARE @TabId INT = 5;               
     DECLARE @SMSLink varchar (200)='';               
     DECLARE @TotalCount int = 0;              
     DECLARE @NotificationId int = 0;              
     DECLARE @datetime datetime;               
                     
     DECLARE @SiteUrl VARCHAR(200) = null;               
   SELECT       
   @SiteUrl =       
    CASE       
     WHEN RIGHT(KeyValue, 1) = '/' THEN LEFT(KeyValue, LEN(KeyValue) - 1)      
     ELSE KeyValue      
    END      
  FROM AppConfig WITH(NOLOCK)      
  WHERE KeyText = 'TalentArbor.SiteUrl' AND ClientID IS NULL;             
             
    CREATE TABLE #BasicSearchRequirement (RequirementID INT);               
 CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);                   
    CREATE TABLE #BasicRemoteRequirement (RequirementID INT);           
    CREATE TABLE #BasicCategoryRequirement (RequirementID INT);           
 CREATE TABLE #BasicCityRequirement (RequirementID INT);               
 CREATE TABLE #BasicStateRequirement (RequirementID INT);               
 CREATE TABLE #BasicZipcodeRequirement (RequirementID INT);               
 CREATE TABLE #BasicCountryRequirement (RequirementID INT);                 
            
 DECLARE @tblJobAlerts AS TABLE           
 (             
  ID INT IDENTITY(1, 1),               
  candidateJobAlertID INT,               
  alertName VARCHAR(100),               
  candidateID INT,               
  email VARCHAR(100),               
  keyword VARCHAR(100),               
  remoteOptionTypeID INT,               
  categoryID INT,               
  jobTypeID INT,             
  Frequency VARCHAR(100));               
               
 INSERT INTO @tblJobAlerts               
 (               
  candidateJobAlertID,               
  alertName,               
  candidateID,               
  email,               
  keyword,               
  remoteOptionTypeID,               
  categoryID,               
  jobTypeID,             
  Frequency)                
 select                
  ja.CandidateJobAlertID,               
  ja.AlertName,               
  ja.CandidateID,               
  ja.Email,               
  ja.Keyword,               
  ja.RemoteOptionTypeID,               
  ja.CategoryID,               
  ja.JobTypeID,             
  f.Frequency               
 from CandidateJobAlert ja with (nolock)               
  inner join CandidateJobAlertFrequencyTxn f with (nolock)            
 on ja.CandidateJobAlertID = f.CandidateJobAlertID               
  where (f.Frequency ='Weekly' and DatePart(weekday,GETDATE())= f.FrequencyDay+1)            
 or f.Frequency='Daily'               
                                         
 SELECT @Max=COUNT(1) FROM @tblJobAlerts               
               
        
        
 WHILE @Min <= @Max               
  BEGIN           
   DECLARE @Cnt INT=0               
   DECLARE             
    @CandidateJobAlertID INT = 0,               
    @AlertName VARCHAR(100) = NULL,               
    @CandidateID INT = 0,               
    @Email VARCHAR(100) = NULL,               
    @Keyword VARCHAR(100) = NULL,               
    @RemoteOptionTypeID INT = 0,               
    @CategoryID INT = 0,               
    @JobTypeID INT = 0,               
    @IsSMS int = 0,               
    @IsEmail int = 0,               
    @IsBrowser int = 0,               
    @candidateMobileNumber VARCHAR(100) = NULL,               
    @JobCount INT = 0,             
    @Frequency VARCHAR(100) = NULL             
                      
   SELECT             
    @CandidateJobAlertID =candidateJobAlertID,               
    @AlertName = alertName,               
    @CandidateID = candidateID,               
    @Email = email,               
    @Keyword = keyword,               
    @RemoteOptionTypeID = remoteOptionTypeID,               
    @CategoryID = categoryID,               
    @JobTypeID = jobTypeID,             
    @Frequency =Frequency             
   FROM @tblJobAlerts               
   WHERE ID = @Min;               
     
     
   IF NOT EXISTS (  
    SELECT 1   
    FROM CandidateFlag   
    WHERE CandidateID = @candidateid AND FlagID In (11,14) 
 )  
 BEGIN  
   IF(@Frequency = 'Daily')             
   BEGIN             
    SELECT @datetime = DATEADD(day, -1, CAST(GETDATE() AS date))              
   END             
    ELSE             
   BEGIN             
    SELECT @datetime = DATEADD(day, -7, CAST(GETDATE() AS date))              
   END                         
               
   DECLARE @tblCandidateJobs AS TABLE               
    (           
    ID INT IDENTITY(1, 1),               
    JobTitleText VARCHAR(100),               
    JobTypeText VARCHAR(100),             
    RemoteOptionType VARCHAR(100),               
    RequirementDuration VARCHAR(100),               
    RequirementID  INT,               
    DepartmentName VARCHAR(100),               
    ClientName VARCHAR(100),               
    Location VARCHAR(100),               
    CreatedDate DateTime,               
    ClientID INT,               
    TotalCount INT);               
                   
    Insert into #BasicSearchRequirement(RequirementID)             
    SELECT            
     RM.RequirementID             
    FROM RequirementStatusTxn CTE WITH(NOLOCK)             
     INNER JOIN .RequirementMaster RM WITH(NOLOCK)            
    ON RM.RequirementID=CTE.RequirementID           
     INNER JOIN JobTypeMaster JTM WITH(NOLOCK)            
    ON JTM.JobTypeID=RM.JobTypeID           
     WHERE StatusID = 1 AND((ISNULL(@JobTypeID,0)>0 AND RM.JobTypeID=@JobTypeID)            
     OR (ISNULL(@JobTypeID,0)=0 AND 1=1))           
           
    IF(@Keyword IS NOT NULL AND @Keyword<>'' AND @Keyword<>'""')           
     BEGIN           
      INSERT INTO #BasicKeywordsRequirement(RequirementID)           
      SELECT           
       RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN #BasicSearchRequirement RR            
       ON RR.RequirementID=RM.RequirementID           
      INNER JOIN JobTitleMaster JT with (nolock)            
       ON JT.JobTitleID = RM.JobTitleID           
      WHERE JT.JobTitleText like '%'+@Keyword+'%'            
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicKeywordsRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
           
    IF EXISTS(select 1 from CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK)            
       Where CandidateJobAlertID = @CandidateJobAlertID)           
     BEGIN           
      INSERT INTO #BasicRemoteRequirement(RequirementID)           
      SELECT RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN #BasicSearchRequirement RR            
       ON RR.RequirementID=RM.RequirementID           
      WHERE RM.RemoteOptionTypeID            
      IN (SELECT           
        RemoteOptionTypeID           
       FROM CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK)           
        WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END        
    ELSE           
     BEGIN           
      INSERT INTO #BasicRemoteRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
           
    IF EXISTS(select 1 from CandidateJobAlertCategoryTxn WITH(NOLOCK)            
       Where CandidateJobAlertID = @CandidateJobAlertID)           
     BEGIN           
      INSERT INTO #BasicCategoryRequirement(RequirementID)           
      SELECT            
       RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN #BasicSearchRequirement RR            
       ON RR.RequirementID=RM.RequirementID           
      WHERE  RM.CategoryID IN (            
       select           
        CategoryID            
       FROM CandidateJobAlertCategoryTxn WITH(NOLOCK)           
       WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicCategoryRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
               
    IF EXISTS(select 1 from CandidateJobAlertLocationTxn WITH(NOLOCK)            
       Where CandidateJobAlertID = @CandidateJobAlertID AND CityID IS NOT NULL)           
     BEGIN           
      INSERT INTO #BasicCityRequirement(RequirementID)           
      SELECT            
       RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN RequirementLocation RL WITH (NOLOCK)            
       ON RL.RequirementID = rm.RequirementID           
      INNER JOIN AddressMaster AM WITH (NOLOCK)            
       ON RL.AddressID = AM.AddressID           
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)            
       ON vw_add.AddressID=AM.AddressID           
      WHERE  vw_add.CityID IN (            
       select            
        CityID            
       FROM CandidateJobAlertLocationTxn WITH(NOLOCK)           
       WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicCityRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
           
    IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK)            
       WHERE CandidateJobAlertID = @CandidateJobAlertID AND StateID IS NOT NULL)           
     BEGIN           
      INSERT INTO #BasicStateRequirement(RequirementID)           
      SELECT RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN RequirementLocation RL WITH (NOLOCK)            
       ON RL.RequirementID = rm.RequirementID           
      INNER JOIN AddressMaster AM WITH (NOLOCK)            
       ON RL.AddressID = AM.AddressID           
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)            
       ON vw_add.AddressID=AM.AddressID           
      WHERE  vw_add.StateID IN (           
       SELECT            
        StateID            
       FROM CandidateJobAlertLocationTxn WITH(NOLOCK)           
        WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicStateRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
               
    IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK)            
       WHERE CandidateJobAlertID = @CandidateJobAlertID AND CountryID IS NOT NULL)           
     BEGIN           
      INSERT INTO #BasicCountryRequirement(RequirementID)           
      SELECT RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN RequirementLocation RL WITH (NOLOCK)            
       ON RL.RequirementID = rm.RequirementID           
      INNER JOIN AddressMaster AM WITH (NOLOCK)            
       ON RL.AddressID = AM.AddressID           
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)            
       ON vw_add.AddressID=AM.AddressID           
      WHERE  vw_add.CountryID IN (           
       SELECT            
        CountryID            
       FROM CandidateJobAlertLocationTxn WITH(NOLOCK)            
       WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicCountryRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
    IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK)           
        WHERE CandidateJobAlertID = @CandidateJobAlertID AND ZIPCode IS NOT NULL)      
     BEGIN           
      INSERT INTO #BasicZipcodeRequirement(RequirementID)           
      SELECT RM.RequirementID           
      FROM RequirementMaster RM with (nolock)           
      INNER JOIN RequirementLocation RL WITH (NOLOCK)            
       ON RL.RequirementID = rm.RequirementID           
      INNER JOIN AddressMaster AM WITH (NOLOCK)            
       ON RL.AddressID = AM.AddressID           
      INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)            
       ON vw_add.AddressID=AM.AddressID           
      WHERE  vw_add.ZIPCodeID IN (           
         SELECT            
         ZIPCode            
    FROM CandidateJobAlertLocationTxn WITH(NOLOCK)           
         WHERE CandidateJobAlertID = @CandidateJobAlertID)           
     END           
    ELSE           
     BEGIN           
      INSERT INTO #BasicZipcodeRequirement(RequirementID)           
      SELECT RequirementID           
      FROM #BasicSearchRequirement            
     END           
           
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
          TotalCount)            
    select           
          JT.JobTitleText           
             ,JTM.JobTypeText           
          ,OTM.DisplayCaption RemoteOptionType           
          ,Rm.RequirementDuration           
          ,Rm.RequirementID           
          ,DM.DepartmentName           
          ,CM.ClientName           
          ,vw_Add.BaseAddress as Location           
          ,RM.CreatedDate            
          ,CM.ClientID           
       ,@TotalCount TotalCount                 
                from  #BasicSearchRequirement k           
    INNER JOIN #BasicKeywordsRequirement keyw           
     ON keyw.RequirementID=k.RequirementID            
     INNER JOIN #BasicRemoteRequirement remo              
     ON remo.RequirementID=k.RequirementID               
    INNER JOIN #BasicCategoryRequirement tcat              
     ON tcat.RequirementID=k.RequirementID              
    INNER JOIN #BasicCityRequirement c              
     ON c.RequirementID=k.RequirementID             
    INNER JOIN #BasicStateRequirement tstate              
     ON tstate.RequirementID=k.RequirementID           
    INNER JOIN #BasicZipcodeRequirement tzip              
     ON tzip.RequirementID=k.RequirementID            
    INNER JOIN #BasicCountryRequirement tcoun             
     ON tcoun.RequirementID=k.RequirementID            
     INNER JOIN RequirementMaster RM WITH (NOLOCK)              
     ON k.RequirementID = RM.RequirementID               
       LEFT JOIN JobTitleMaster JT with (nolock)            
             on JT.JobTitleID = RM.JobTitleID           
       LEFT JOIN JobTypeMaster JTM with (nolock)            
             on JTM.JobTypeID = RM.JobTypeID     
       LEFT JOIN RemoteOptionTypeMaster OTM with (nolock)            
             on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID           
       LEFT JOIN DepartmentMaster DM with (nolock)            
             on DM.DepartmentID = RM.DepartmentID           
       LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)            
             ON CM.ClientID = RM.ClientID           
       LEFT JOIN RequirementLocation RL WITH (NOLOCK)            
             ON RL.RequirementID = rm.RequirementID           
       LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)            
             ON vw_add.AddressID=RL.AddressID           
                where Rm.CreatedDate >@datetime             
                      order by Rm.CreatedDate              
               
    SELECT @TotalCount = COUNT(*) FROM @tblCandidateJobs;               
    select @SMSLink = 'Your'+@AlertName+'alert found New jobs today.<a href="'+@SiteUrl+'/job-seeker/jobs?tabid='+Ltrim(Rtrim(str(@TabId)))+'&alertid='+Ltrim(Rtrim(str(@CandidateJobAlertID)))+'">Click here to view new jobs</a>';               
              
    SELECT             
       @IsSMS = IsSMS,               
       @IsEmail = IsEmail,               
       @IsBrowser = IsBrowser                
    from CandidatePreferredCommunicationTxn WITH(NOLOCK)               
    where CandidateID = @CandidateID and PreferredCommunicationID = 1;               
               
    SELECT             
       @candidateMobileNumber = Mobile              
    FROM CandidateMaster WITH(NOLOCK)               
    WHERE CandidateID = @CandidateID               
               
    IF (@TotalCount > 0)               
    BEGIN               
     IF(@IsBrowser = 1)               
     BEGIN               
      select @NotificationId = NotificationID from NotificationNameMaster where NotificationName = 'Candidate Job Alert'             
         exec Usp_SC_Comm_I_RTNCloudCandidateNotification @CandidateID,@NotificationId,@CandidateJobAlertID,@TotalCount             
     END               
             
    IF(@IsEmail = 1)               
    BEGIN               
     DECLARE @EmailToCandidateID INT= 0;               
     DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL               
     DECLARE @EmailBody VARCHAR(MAX)=NULL               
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
     select Top 3            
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
                  
            
    select @EmailBodyReplace as EmailBodyReplace        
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
      @Email,           
      'Job Seeker Matching Jobs',               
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
           
    END               
    END             
                
    delete from #BasicSearchRequirement               
    delete from #BasicKeywordsRequirement                   
    delete from #BasicRemoteRequirement           
    delete from #BasicCategoryRequirement           
    delete from #BasicCityRequirement             
    delete from #BasicStateRequirement             
    delete from #BasicZipcodeRequirement             
    delete from #BasicCountryRequirement           
  END         
    SET @Min = @Min + 1;               
  END               
               
 drop table #BasicSearchRequirement               
 drop table #BasicKeywordsRequirement                
    drop table #BasicRemoteRequirement           
    drop table #BasicCategoryRequirement           
 drop table #BasicCityRequirement             
 drop table #BasicStateRequirement        
 drop table #BasicZipcodeRequirement             
 drop table #BasicCountryRequirement           
   END TRY               
  BEGIN CATCH                  
   EXEC uspErrorHandling;               
  END CATCH;               
END

GO

