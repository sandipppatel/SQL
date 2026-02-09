
CREATE PROCEDURE [Usp_SC_EmailforSupportProviderCandidatejobAlert1]    
-- =======================================================    
-- Author  : Vishakha Thorave    
-- Create date : 21 Julay 2023    
-- Description : Provider Job Alerts    
-- Command     : exec Usp_SC_SupportProviderCandidatejobAlert1     
-- =======================================================    
 -- Add the parameters for the stored procedure here  
@UserID INT = 0,  
@JobAlertID INT = 0    
AS    
BEGIN     
 BEGIN TRY    
     SET NOCOUNT ON;    
     DECLARE @Id INT= 1;        
     DECLARE @NotificationId int = 0;   
     DECLARE @datetime datetime;             
     DECLARE @SiteUrl VARCHAR(200) = null; 
	 declare @JobMin int = 1; 
	 declare @JobMax int = 0; 
     select @SiteUrl = KeyValue from AppConfig where KeyText= 'TalentArbor.SiteUrl' and ClientID IS NULL    
	 
     DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)    
     DECLARE @RequirementFinal TABLE (RequirementID INT)    
     DECLARE @Requirementflitered TABLE (RequirementID INT)    
       
     DECLARE @AssociateClient TABLE (ClientID INT);    
    
     DECLARE @tblJobAlerts AS TABLE    
       (ID INT IDENTITY(1, 1),    
        SupportProviderJobAlertID INT,    
        alertName VARCHAR(100),    
        UserID INT,    
        email VARCHAR(100),    
        keyword VARCHAR(100),    
        jobTypeID INT,
		frequency VARCHAR(100) );
		    
     INSERT INTO @tblJobAlerts    
     (    
        SupportProviderJobAlertID,    
        alertName,    
        UserID,    
        email,    
        keyword,          
        jobTypeID,
		frequency)     
      select     
        ja.SupportProviderJobAlertID,    
        ja.AlertName,    
        ja.UserID,    
        ja.Email,    
        ja.Keyword,    
        ja.JobTypeID,
		f.Frequency    
      from SupportProviderJobAlert ja with (nolock)    
         inner join SupportProviderJobAlertFrequencyTxn f with (nolock)     
      on ja.SupportProviderJobAlertID = f.SupportProviderJobAlertID       
      where ja.SupportProviderJobAlertID =@JobAlertID and ja.UserID =@UserID  
  
         
        DECLARE        
            @AlertName VARCHAR(100) = NULL,     
            @Email VARCHAR(100) = NULL,    
            @Keyword VARCHAR(100) = NULL,    
            @RemoteOptionTypeID INT = 0,    
            @CategoryID INT = 0,    
            @JobTypeID INT = 0,    
            @IsSMS int = 0,    
            @IsEmail int = 0,    
            @IsBrowser int = 0,    
            @MobileNumber VARCHAR(100) = NULL,    
            @JobCount INT = 0,
			@Frequency VARCHAR(100) = NULL     
           
        SELECT  top 1   
            @AlertName = alertName,       
            @Email = email,    
            @Keyword = keyword,    
            @JobTypeID = jobTypeID,
			@Frequency =Frequency   
            FROM @tblJobAlerts   
  
    
	     IF(@Frequency = 'Daily')  
         BEGIN  
            SELECT @datetime = DATEADD(day, -1, CAST(GETDATE() AS date))   
         END  
           ELSE  
         BEGIN  
            SELECT @datetime = DATEADD(day, -7, CAST(GETDATE() AS date))   
         END  
  
         set @datetime= '2021-12-11 00:00:00.000'  

       DECLARE @JobListFinal TABLE     
                (    
                    JobTitleText VARCHAR(100),    
                    JobTypeText VARCHAR(100),    
                    RemoteOptionType  VARCHAR(100),    
                    Duration VARCHAR(100),    
                    RequirementID INT,          
                    DepartmentName VARCHAR(100),    
                    Location  VARCHAR(100))    
        
          DECLARE @Cnt INT=0    
          DECLARE @CompanyID INT=0    
    
          select  @CompanyID = CompanyID from UserMaster where UserID = @UserID;    
        
    
          DECLARE @IsVMP BIT    
          SELECT @IsVMP=ISNULL(IsVMP,0) FROM CompanyMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID    
              
          IF(@IsVMP=1)    
           BEGIN    
           INSERT INTO @AssociateClient(ClientID)    
               SELECT CRT.ClientID    
           FROM ClientReferralTxn CRT WITH (NOLOCK)     
               INNER JOIN ClientMaster C WITH (NOLOCK)    
               ON C.ClientID = CRT.ClientID      
               INNER JOIN CompanyMaster CM WITH (NOLOCK)     
           ON CM.CompanyID = CRT.ReferredByCompanyID      
                INNER JOIN ClientReferralStatusTxn CRST WITH (NOLOCK)     
           ON CRST.ClientReferralTxnId = CRT.ClientReferralTxnId            
                WHERE ReferredByCompanyID = @CompanyID    
              AND CM.IsActive=1 --client Status Active    
              AND CRT.IsActive=1 -- associate employer status active    
                AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved     
           END    
            ELSE    
           BEGIN    
          INSERT INTO @AssociateClient(ClientID)    
          SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1    
         END    
    
    IF(@Keyword IS NOT NULL AND @Keyword<>'')    
     BEGIN    
      SET @Cnt=@Cnt+1    
         INSERT INTO @RequirementSearch(ID,RequirementID)    
         SELECT @Cnt,RM.RequirementID    
         FROM RequirementMaster RM with (nolock)    
            INNER JOIN @AssociateClient AC     
                ON AC.ClientID=RM.ClientID    
         INNER JOIN JobTitleMaster JT with (nolock)     
          ON JT.JobTitleID = RM.JobTitleID    
         WHERE JT.JobTitleText like '%'+@Keyword+'%'     
     END    
     IF EXISTS(select 1 from SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertID)    
     BEGIN    
        SET @Cnt=@Cnt+1    
        INSERT INTO @RequirementSearch(ID,RequirementID)    
        SELECT @Cnt,RM.RequirementID    
        FROM RequirementMaster RM with (nolock)    
        INNER JOIN @AssociateClient AC     
            ON AC.ClientID=RM.ClientID    
        WHERE  RM.RemoteOptionTypeID IN ( select RemoteOptionTypeID FROM SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK)    
          WHERE SupportProviderJobAlertID = @JobAlertID)    
    END    
     IF EXISTS(select 1 from SupportProviderJobAlertCategoryTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertID)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN @AssociateClient AC     
         ON AC.ClientID=RM.ClientID    
     WHERE  RM.CategoryID IN ( select CategoryID FROM SupportProviderJobAlertCategoryTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertID)    
    END      
     IF EXISTS(select 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @JobAlertID AND CityID IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN @AssociateClient AC     
         ON AC.ClientID=RM.ClientID    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.CityID IN ( select CityID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertID)    
    END    
     IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertID AND StateID IS NOT NULL)  
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN @AssociateClient AC     
         ON AC.ClientID=RM.ClientID    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID         INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.StateID IN ( SELECT StateID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertID)    
    END    
     IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertID AND CountryID IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN @AssociateClient AC     
         ON AC.ClientID=RM.ClientID    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.CountryID IN ( SELECT CountryID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertID)    
    END    
     IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @JobAlertID AND ZIPCode IS NOT NULL)    
    BEGIN    
     SET @Cnt=@Cnt+1    
     INSERT INTO @RequirementSearch(ID,RequirementID)    
     SELECT @Cnt,RM.RequirementID    
     FROM RequirementMaster RM with (nolock)    
     INNER JOIN @AssociateClient AC     
         ON AC.ClientID=RM.ClientID    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)     
      ON RL.RequirementID = rm.RequirementID    
     INNER JOIN AddressMaster AM WITH (NOLOCK)     
      ON RL.AddressID = AM.AddressID    
     INNER JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
      ON vw_add.AddressID=AM.AddressID    
     WHERE  vw_add.ZIPCodeID IN ( SELECT ZIPCode FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)    
       WHERE SupportProviderJobAlertID = @JobAlertID)    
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
    
     SELECT @JobCount = COUNT(*) FROM @RequirementFinal;    
        INSERT INTO @JobListFinal    
             (       
           JobTitleText,    
                 JobTypeText,    
              RemoteOptionType,    
              Duration,    
              RequirementID,          
              DepartmentName,    
              Location    
       )      
             select top 3    
               JT.JobTitleText    
              ,JTM.JobTypeText    
              ,OTM.DisplayCaption RemoteOptionType    
              ,Rm.RequirementDuration    
              ,Rm.RequirementID          
              ,DM.DepartmentName    
              ,vw_Add.BaseAddress as Location          
       from @RequirementFinal RF     
             inner join  RequirementMaster RM with (nolock)    
          on RF.RequirementID = RM.RequirementID    
    left join JobTitleMaster JT with (nolock)     
          on JT.JobTitleID = RM.JobTitleID    
    left join JobTypeMaster JTM with (nolock)     
          on JTM.JobTypeID = RM.JobTypeID    
    left join RemoteOptionTypeMaster OTM with (nolock)     
          on OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID    
    left join DepartmentMaster DM with (nolock)     
          on DM.DepartmentID = RM.DepartmentID    
    LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)     
          ON CM.ClientID = RM.ClientID    
    LEFT JOIN RequirementLocation RL WITH (NOLOCK)     
          ON RL.RequirementID = rm.RequirementID    
    LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)     
          ON vw_add.AddressID=RL.AddressID    
       order by rm.CreatedDate     
            
       SELECT     
          @IsSMS = IsSMS,    
          @IsEmail = IsEmail,    
          @IsBrowser = IsBrowser     
          from UserPreferredCommunicationTxn      
          where UserID = @UserID and PreferredCommunicationID = 1;    
    
         delete from @AssociateClient    
         delete from @RequirementSearch     
         delete from @RequirementFinal    
         delete from @Requirementflitered     
   

          IF(@IsBrowser = 1)    
          BEGIN    
            exec Usp_SC_supportProvider_I_Notification @UserID,67,@JobAlertID,@JobCount    
          END     
         IF(@IsEmail = 1)    
          BEGIN    
        
            DECLARE @EmailToCandidateID INT= 0;    
            DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL    
            DECLARE @EmailBody VARCHAR(MAX)=NULL    
            DECLARE @TableHTML VARCHAR(MAX)='';    
            SELECT @EmailBody = Body from [TenantTemplateTxn] where Title='Jobseeker Alert Email'    
            SET @EmailBodyReplace =@EmailBody   

	    DECLARE @tblJobs AS TABLE    
       (ID INT IDENTITY(1, 1),
	    RequirementID int,   
        Location VARCHAR(100),    
        RemoteOptionType VARCHAR(100),    
        Duration VARCHAR(100),    
        JobTypeText VARCHAR(100),    
		DepartmentName VARCHAR(100) );

		Insert into @tblJobs
		   (RequirementID,  
		   Location,    
           RemoteOptionType ,    
           Duration,    
           JobTypeText,    
		   DepartmentName)
        select Top 3 
		   RequirementID,
		   Location,    
           RemoteOptionType ,    
           Duration,    
           JobTypeText,    
		   DepartmentName 
		from @JobListFinal  

		select @JobMax = count(1) from @tblJobs

		Declare @tempRequirementID VARCHAR(100) =null; 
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
			 @tempLocation =Location,
			 @tempRemoteOptionType = RemoteOptionType,
			 @tempDuration = Duration,
			 @tempJobTypeText = JobTypeText,
			 @tempDepartmentName = DepartmentName 
			 from @tblJobs where ID = @JobMin;

			 select @row1 = ISNULL(@tempLocation,'')+ISNULL(+' ('+@tempRemoteOptionType+')','');
			 select @row2 = ISNULL(@tempDuration+', ','')+ISNULL(@tempJobTypeText,'');
			 select @row3 = ISNULL(@tempDepartmentName,'')
			 --select @row1 = '';
			 --select @row2 = '';
			 --select @row3 = '';
 
		      SELECT @TableHTML = @TableHTML +'<tr><td colspan="2">'+  
               '<a style="text-decoration: none;" href="'+@SiteUrl+'/SupportProvider/login?ReturnUrl=/SupportProvider/Jobs/Details?id='+dbo.AESEncrypt(dbo.UrlEncode(LTRIM(RTRIM(STR(@tempRequirementID)))))+  
                +'%26screen='+dbo.AESEncrypt(dbo.UrlEncode('email'))+'">  
                <h3 style="color:#0C61E7;font-size:20px; margin-bottom:2px;font-weight: 600;">'+ISNULL(@tempJobTypeText,'')+'</h3>  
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
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlertJobs#',ISNULL(@SiteUrl+'/SupportProvider/login?ReturnUrl=/SupportProvider/JobAlert?id='+LTRIM(RTRIM(STR(@JobAlertID))),''));    
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlert#', ISNULL(@AlertName,''));    
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#LoginLink#',ISNULL(@SiteUrl+'/SupportProvider',''));    
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#NOofJobs#',ISNULL(@JobCount,''))     
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#CommunicationPrefernceLink#',ISNULL(@SiteUrl+'/SupportProvider/login?ReturnUrl=/SupportProvider/Account/CommunicationPrefrences',''));    
               
                                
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
           'Your Matching Jobs',    
           @EmailBodyReplace,    
           GETDATE(),    
           9,     
           2,               
           @UserID);   
		   
		  set @Id = (select IDENT_CURRENT('EmailToCandidate'))   
          END    
    delete from @JobListFinal    
        
	   select @Id  	       
   END TRY    
  BEGIN CATCH       
   EXEC uspErrorHandling;    
  END CATCH;    
END

GO

