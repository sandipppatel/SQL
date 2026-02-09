
CREATE PROCEDURE [Usp_SC_CandidatejobAlert_Backup]    
-- =======================================================    
-- Author  : Vishakha Thorave    
-- Create date : 10 April 2023    
-- Description : Candidate Job Alerts    
-- exec Usp_SC_CandidatejobAlert    
-- =======================================================    
 -- Add the parameters for the stored procedure here    
AS    
BEGIN     
 BEGIN TRY    
       SET NOCOUNT ON;    
             
     DECLARE @Min INT= 1, @Max INT= 0;    
     DECLARE @JobMin INT= 1;    
     DECLARE @UserId INT = 1; --autoUser    
     DECLARE @TabId INT = 5;    
     DECLARE @SMSLink varchar (200)='';    
     DECLARE @TotalCount int = 0;   
  DECLARE @NotificationId int = 0;   
  DECLARE @datetime datetime;    
          
     DECLARE @SiteUrl VARCHAR(200) = null;    
     select @SiteUrl = KeyValue from AppConfig where KeyText= 'TalentArbor.SiteUrl' and ClientID IS NULL    
  
     DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)    
     DECLARE @RequirementFinal TABLE (RequirementID INT)    
     DECLARE @Requirementflitered TABLE (RequirementID INT)    
    
      --KeyValue from AppConfig where KeyText ='SiteUrl' and ClientID IS NULL    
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
   Frequency VARCHAR(100)  
   );    
    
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
    Frequency  
   )     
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
         inner join CandidateJobAlertFrequencyTxn f     
      with (nolock) on ja.CandidateJobAlertID = f.CandidateJobAlertID    
      where (f.Frequency ='Weekly' and DatePart(weekday,GETDATE())= f.FrequencyDay+1) or f.Frequency='Daily'    
                            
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
  
  IF(@Frequency = 'Daily')  
   BEGIN  
      SELECT @datetime = DATEADD(day, -1, CAST(GETDATE() AS date))   
   END  
     ELSE  
   BEGIN  
      SELECT @datetime = DATEADD(day, -7, CAST(GETDATE() AS date))   
   END  
  
  set @datetime= '2021-12-11 00:00:00.000'  
    
        DECLARE @tblCandidateJobs AS TABLE    
             (ID INT IDENTITY(1, 1),    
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
    
    
     IF(@Keyword IS NOT NULL AND @Keyword<>'')    
     BEGIN    
      SET @Cnt=@Cnt+1    
      INSERT INTO @RequirementSearch(ID,RequirementID)    
      SELECT @Cnt,RM.RequirementID    
      FROM RequirementMaster RM with (nolock)    
          INNER JOIN JobTitleMaster JT with (nolock)     
         ON JT.JobTitleID = RM.JobTitleID    
         WHERE JT.JobTitleText like '%'+@Keyword+'%'     
     END    
       IF EXISTS(select 1 from CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where CandidateJobAlertID = @CandidateJobAlertID)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     WHERE  RM.RemoteOptionTypeID IN ( select RemoteOptionTypeID FROM CandidateJobAlertRemoteOptionTypeTxn WITH(NOLOCK)    
       WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END    
       IF EXISTS(select 1 from CandidateJobAlertCategoryTxn WITH(NOLOCK) Where CandidateJobAlertID = @CandidateJobAlertID)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     WHERE  RM.CategoryID IN ( select CategoryID FROM CandidateJobAlertCategoryTxn WITH(NOLOCK)    
       WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END       
       IF EXISTS(select 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) Where CandidateJobAlertID = @CandidateJobAlertID AND CityID IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.CityID IN ( select CityID FROM CandidateJobAlertLocationTxn WITH(NOLOCK)    
       WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END    
       IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @CandidateJobAlertID AND StateID IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.StateID IN ( SELECT StateID FROM CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END    
       IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @CandidateJobAlertID AND CountryID IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.CountryID IN ( SELECT CountryID FROM CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END    
       IF EXISTS(SELECT 1 from CandidateJobAlertLocationTxn WITH(NOLOCK) WHERE CandidateJobAlertID = @CandidateJobAlertID AND ZIPCode IS NOT NULL)    
       BEGIN    
         SET @Cnt=@Cnt+1    
  INSERT INTO @RequirementSearch(ID,RequirementID)    
         SELECT @Cnt,RM.RequirementID    
         FROM RequirementMaster RM with (nolock)    
         INNER JOIN RequirementLocation RL WITH (NOLOCK)     
          ON RL.RequirementID = rm.RequirementID    
         INNER JOIN AddressMaster AM WITH (NOLOCK)     
          ON RL.AddressID = AM.AddressID    
         INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
          ON vw_add.AddressID=AM.AddressID    
         WHERE  vw_add.ZIPCodeID IN ( SELECT ZIPCode FROM CandidateJobAlertLocationTxn WITH(NOLOCK)    
           WHERE CandidateJobAlertID = @CandidateJobAlertID)    
    END    
       
      
         ;WITH ReqIDs  AS     
         (    
          SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN,     
          tt.RequirementID     
          FROM @RequirementSearch tt    
         )          
             Insert into @RequirementFinal (RequirementID)     
             SELECT ttt.RequirementID    
             FROM ReqIDs  ttt     
             WHERE rn = @Cnt     
         
       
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
           SELECT    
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
             ,COUNT(0) OVER () AS TotalCount    
    from @RequirementFinal RF             
    inner join RequirementMaster RM with (nolock)    
          on RM.RequirementID = RF.RequirementID    
    LEFT JOIN JobTitleMaster JT with (nolock)     
          on JT.JobTitleID = RM.JobTitleID    
    LEFT JOIN JobTypeMaster JTM with (nolock)     
          on JTM.JobTypeID = RM.JobTypeID    
    LEFT JOIN RemoteOptionTypeMaster OTM with (nolock)     
          on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID    
    left join DepartmentMaster DM with (nolock)     
          on DM.DepartmentID = RM.DepartmentID    
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)     
          ON CM.ClientID = RM.ClientID    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
          ON RL.RequirementID = rm.RequirementID    
    LEFT JOIN AddressMaster AM WITH (NOLOCK)     
          ON RL.AddressID = AM.AddressID    
    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
          ON vw_add.AddressID=AM.AddressID   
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
      select  @NotificationId = NotificationID from NotificationNameMaster where NotificationName = 'Candidate Job Alert'  
                  exec Usp_SC_Comm_I_RTNCloudCandidateNotification @CandidateID,@NotificationId,@CandidateJobAlertID,@TotalCount  
               END    
  
             IF(@IsEmail = 1)    
             BEGIN    
               DECLARE @EmailToCandidateID INT= 0;    
               DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL    
               DECLARE @EmailBody VARCHAR(MAX)=NULL    
               DECLARE @TableHTML VARCHAR(MAX)='';    
               SELECT @EmailBody = Body from [TenantTemplateTxn] where Title='Jobseeker Alert Email'  --AND TenantMasterId=11     
               SET @EmailBodyReplace =@EmailBody    
            
               SELECT top 3 @TableHTML = @TableHTML +'<tr><td colspan="2">'+  
               '<a style="text-decoration: none;" href="'+@SiteUrl+'/login?ReturnUrl=/JobSeekerJobs/JobDetails?rid='+LTRIM(RTRIM(STR(RequirementID)))+  
         '%26clientid='+LTRIM(RTRIM(STR(ClientID)))+'">  
                <h3 style="color:#0C61E7;font-size:20px; margin-bottom:2px;font-weight: 600;">'+ISNULL(JobTitleText,'')+'</h3>  
               </a>'+'<p style="margin-bottom: 10px;margin-top: 2px;">  
               <img src="'+@SiteUrl+'/mail-images/location-icon-grey.png" />&nbsp;'+  
               ISNULL(Location,'')+' ('+ISNULL(RemoteOptionType,'')+')<br />'+  
               '<img src="'+@SiteUrl+'/mail-images/timer-icon-grey.png"/>&nbsp;'+ISNULL(RequirementDuration,'')+','+ISNULL(JobTypeText,'')+' <br />'+  
              '<img src="'+@SiteUrl+'/mail-images/technology-icon-grey.png"/>&nbsp;'+ISNULL(DepartmentName,'')+'<br/></p></td></tr>' from @tblCandidateJobs    
    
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
                  9,     
                  2,               
                  1);    
             END    
           END   
        
         delete from @RequirementSearch     
         delete from @RequirementFinal    
         delete from @tblCandidateJobs    
     SET @Min = @Min + 1;    
       END    
    
   END TRY    
  BEGIN CATCH       
   EXEC uspErrorHandling;    
  END CATCH;    
END

GO

