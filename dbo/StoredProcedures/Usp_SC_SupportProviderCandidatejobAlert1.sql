
CREATE PROCEDURE[Usp_SC_SupportProviderCandidatejobAlert1]    
-- =======================================================    
-- Author  : Vishakha Thorave    
-- Create date : 21 Julay 2023    
-- Description : Provider  Job Alerts    
-- Command     : exec Usp_SC_SupportProviderCandidatejobAlert1     
-- =======================================================    
 -- Add the parameters for the stored procedure here    
AS    
BEGIN     
 BEGIN TRY    
       SET NOCOUNT ON;    
             
		DECLARE @Min INT= 1, @Max INT= 0;    
		DECLARE @JobMin INT= 1; 
		declare @JobMax int = 0;       
		DECLARE @SMSLink varchar (200)='';  
		DECLARE @NotificationId int = 0;   
		DECLARE @datetime datetime;      
		DECLARE @SiteUrl VARCHAR(200) = null; 
   
		select @SiteUrl = KeyValue from AppConfig where KeyText= 'TalentArbor.SiteUrl' and ClientID IS NULL    
    
    
		CREATE TABLE #AssociateClient (ClientID INT);
		CREATE TABLE #BasicSearchRequirement (RequirementID INT);
		CREATE TABLE #BasicKeywordsRequirement (RequirementID INT);
		CREATE TABLE #BasicRemoteRequirement (RequirementID INT);
		CREATE TABLE #BasicCategoryRequirement (RequirementID INT);
		CREATE TABLE #BasicCityRequirement (RequirementID INT);
		CREATE TABLE #BasicStateRequirement (RequirementID INT);
		CREATE TABLE #BasicCountryRequirement (RequirementID INT);
		CREATE TABLE #BasicZipcodeRequirement (RequirementID INT);   
    
		DECLARE @tblJobAlerts AS TABLE    
			(
			ID INT IDENTITY(1, 1),    
			AlertId INT,    
			alertName VARCHAR(100),    
			UserID INT,    
			Email VARCHAR(100),    
			Keyword VARCHAR(100),    
			JobTypeID INT,
			Frequency VARCHAR(100));
		    
			INSERT INTO @tblJobAlerts    
			(    
				AlertId,    
				AlertName,    
				UserID,    
				Email,    
				Keyword,          
				JobTypeID,
				Frequency)     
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
				where (f.Frequency ='Weekly' and  DatePart(weekday,GETDATE())= f.FrequencyDay+1)     
			or f.Frequency = 'Daily'     
                            
              
		   SELECT @Max=COUNT(1) FROM @tblJobAlerts        
        
			WHILE @Min <= @Max    
			BEGIN     
				DECLARE     
				@SupportProviderJobAlertID INT = 0,    
				@AlertName VARCHAR(100) = NULL,    
				@UserID INT = 0,    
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
           
				SELECT     
				@SupportProviderJobAlertID = AlertId,    
				@AlertName = alertName,    
				@UserID = UserID,    
				@Email = email,    
				@Keyword = keyword,    
				@JobTypeID = jobTypeID,
				@Frequency =Frequency   
				FROM @tblJobAlerts    
				WHERE ID = @Min;    
    

	  --   IF(@Frequency = 'Daily')  
      --   BEGIN  
      --      SELECT @datetime = DATEADD(day, -1, CAST(GETDATE() AS date))   
      --   END  
      --     ELSE  
      --   BEGIN  
      --      SELECT @datetime = DATEADD(day, -7, CAST(GETDATE() AS date))   
      --   END 
		 
			IF(@Frequency = 'Daily')  
			BEGIN  
				SELECT @datetime = DATEADD(year, -10, CAST(GETDATE() AS date))   
			END  
				ELSE  
			BEGIN  
				SELECT @datetime = DATEADD(year, -10, CAST(GETDATE() AS date))   
			END 
  

			DECLARE @JobListFinal TABLE     
				(JobTitleText VARCHAR(100),    
				JobTypeText VARCHAR(100),    
				RemoteOptionType  VARCHAR(100),    
				Duration VARCHAR(100),    
				RequirementID INT,          
				DepartmentName VARCHAR(100),    
				Location  VARCHAR(100))            
  
			DECLARE @CompanyID INT=0    
			DECLARE @IsVMP BIT
			SELECT  @CompanyID = CompanyID from UserMaster WITH(NOLOCK) where UserID = @UserID;      
			SELECT @IsVMP=ISNULL(IsVMP,0) FROM CompanyMaster WITH(NOLOCK) WHERE CompanyID=@CompanyID    
              
			IF(@IsVMP=1)
					BEGIN
						INSERT INTO #AssociateClient(ClientID)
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
						INSERT INTO #AssociateClient(ClientID)
						SELECT ClientID FROM ClientMaster CM WITH(NOLOCK)  WHERE CM.IsActive=1
					END

				INSERT INTO #BasicSearchRequirement
				SELECT DISTINCT RM.RequirementID
				FROM RequirementMaster RM WITH (NOLOCK)
				INNER JOIN #AssociateClient AC 
					ON AC.ClientID=RM.ClientID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)
					ON RST.RequirementID = RM.RequirementID
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				WHERE StatusID IN (1,7) -- Open Status/Pipeline
					AND ISNULL(RequirementCloseTentativeDate,GETDATE())>=GETDATE() --close Date Todat or Greter then Today
					AND RUT.IsTLApproved=1 -- IS Approved by Accounrt Manager or Tema Lead

	       IF @Keyword IS NOT NULL AND @Keyword <> '""'
					BEGIN
						print 'keywords'	
						SET @Keyword = dbo.Udf_SC_ProperStringforFullTextSearch(@Keyword);  
						INSERT INTO #BasicKeywordsRequirement
						SELECT DISTINCT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						INNER JOIN JobTitleMASter JT WITH (NOLOCK)
							ON RM.JobTitleID = JT.JobTitleID
						WHERE CONTAINS(JT.JobTitleText, @Keyword)							
					END
				ELSE
					BEGIN
						INSERT INTO #BasicKeywordsRequirement
						SELECT RequirementID
							FROM #BasicSearchRequirement tmp 					
					END

				IF EXISTS(select 1 from SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @SupportProviderJobAlertID)
					BEGIN
						print 'remote type'
						INSERT INTO #BasicRemoteRequirement
						SELECT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						LEFT JOIN RemoteOptionTypeMaster ROTM WITH(NOLOCK)
							ON ROTM.RemoteOptionTypeID=RM.RemoteOptionTypeID
						WHERE   RM.RemoteOptionTypeID IN ( select RemoteOptionTypeID FROM SupportProviderJobAlertRemoteOptionTypeTxn WITH(NOLOCK)
							 WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)			    
					END
				ELSE
					BEGIN
						INSERT INTO #BasicRemoteRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END

				IF EXISTS(select 1 from SupportProviderJobAlertCategoryTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @SupportProviderJobAlertID)
					BEGIN
						INSERT INTO #BasicCategoryRequirement
							SELECT RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN #BasicSearchRequirement tmp 
								ON tmp.RequirementID=RM.RequirementID
							Inner join Categorymaster cat WITH(NOLOCK)
								ON cat.CategoryID=RM.CategoryID
							WHERE  RM.CategoryID IN ( select CategoryID FROM SupportProviderJobAlertCategoryTxn WITH(NOLOCK)
								WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)
					END
				ELSE
					BEGIN
						INSERT INTO #BasicCategoryRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END

				IF EXISTS(select 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) Where SupportProviderJobAlertID = @SupportProviderJobAlertID AND CityID IS NOT NULL)
					BEGIN
						print 'not any of this state or city or xipcode'		
						INSERT INTO #BasicCityRequirement
						SELECT RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN #BasicSearchRequirement tmp 
							ON tmp.RequirementID=RM.RequirementID
						INNER JOIN RequirementLocation RL WITH (NOLOCK)
							ON RM.RequirementID = RL.RequirementID
						INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
							ON RL.AddressID=RLOC.AddressID
						WHERE  RLOC.CityID IN ( select CityID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
						 WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)
					END
				ELSE
					BEGIN
						INSERT INTO #BasicCityRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END				
				
				IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID AND StateID IS NOT NULL)
					BEGIN
							INSERT INTO #BasicStateRequirement
							SELECT RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN #BasicSearchRequirement tmp 
								ON tmp.RequirementID=RM.RequirementID
							INNER JOIN RequirementLocation RL WITH (NOLOCK)
								ON RM.RequirementID = RL.RequirementID
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
								ON RL.AddressID=RLOC.AddressID						
							WHERE  RLOC.StateID IN ( SELECT StateID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
								WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)
					END
				ELSE
					BEGIN
						INSERT INTO #BasicStateRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END
			
				IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID AND CountryID IS NOT NULL)
					BEGIN
							INSERT INTO #BasicCountryRequirement
							SELECT RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN #BasicSearchRequirement tmp 
								ON tmp.RequirementID=RM.RequirementID
							INNER JOIN RequirementLocation RL WITH (NOLOCK)
								ON RM.RequirementID = RL.RequirementID
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
								ON RL.AddressID=RLOC.AddressID						
							WHERE  RLOC.CountryID IN( SELECT CountryID FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
							 WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)
					END
				ELSE
					BEGIN
						INSERT INTO #BasicCountryRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END

				IF EXISTS(SELECT 1 from SupportProviderJobAlertLocationTxn WITH(NOLOCK) WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID AND ZIPCode IS NOT NULL)
					BEGIN
							INSERT INTO #BasicZipcodeRequirement
							SELECT RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN #BasicSearchRequirement tmp 
								ON tmp.RequirementID=RM.RequirementID
							INNER JOIN RequirementLocation RL WITH (NOLOCK)
								ON RM.RequirementID = RL.RequirementID
							INNER JOIN vw_SC_AddressDetail RLOC WITH(NOLOCK)
								ON RL.AddressID=RLOC.AddressID						
							WHERE  RLOC.ZIPCodeID IN( SELECT ZIPCode FROM SupportProviderJobAlertLocationTxn WITH(NOLOCK)
							 WHERE SupportProviderJobAlertID = @SupportProviderJobAlertID)
					END
				ELSE
					BEGIN
						INSERT INTO #BasicZipcodeRequirement
						SELECT RequirementID
						FROM #BasicSearchRequirement tmp 
					END
	 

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
      FROM #BasicKeywordsRequirement k
				INNER JOIN #BasicCountryRequirement c ON c.RequirementID=k.RequirementID
				INNER JOIN #BasicRemoteRequirement rmt ON rmt.RequirementID=k.RequirementID
				INNER JOIN #BasicCategoryRequirement cat ON cat.RequirementID=k.RequirementID
				INNER JOIN #BasicCityRequirement emp ON emp.RequirementID=k.RequirementID
				INNER JOIN #BasicStateRequirement rad ON rad.RequirementID=k.RequirementID
				INNER JOIN #BasicZipcodeRequirement zip ON zip.RequirementID=k.RequirementID
				INNER JOIN #BasicCountryRequirement county ON county.RequirementID=k.RequirementID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON k.RequirementID = RM.RequirementID             
				LEFT JOIN UserRequirementActivityTxn UT WITH (NOLOCK) 
					ON UT.RequirementID = RM.RequirementID and UT.UserID = @UserId and UT.JobActivityTypeID = 2 
				LEFT JOIN ClientMaster Client WITH(NOLOCK) 
					ON Client.ClientID=RM.ClientID
				LEFT JOIN JobTitleMaster JT WITH (NOLOCK)  
					ON JT.JobTitleID = RM.JobTitleID
				LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)  
					ON JTM.JobTypeID = RM.JobTypeID
				LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK) 
					ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
				LEFT JOIN DepartmentMaster DM WITH (NOLOCK) 
					ON DM.DepartmentID = RM.DepartmentID
				LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK) 
					ON CM.ClientID = RM.ClientID and CM.IsActive = 1
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
					ON RL.RequirementID = rm.RequirementID
				LEFT JOIN AddressMaster AM WITH (NOLOCK) 
					ON RL.AddressID = AM.AddressID
				LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK) 
					ON vw_add.AddressID=AM.AddressID
				LEFT JOIN (
					SELECT  MAX(ClientID) as ReferralClientID 
						FROM ClientReferralTxn CRT WITH(NOLOCK)
						INNER JOIN ClientReferralStatusTxn CRST WITH(NOLOCK)
							ON CRT.ClientReferralTxnId=CRST.ClientReferralTxnId
						WHERE CRT.ReferredByCompanyID=@CompanyID
					       AND CRT.IsActive=1 -- associate employer status active
					       AND CRST.AssociatedEmployerStatusMasterID=1 -- associate is approved
						GROUP BY ClientID
		      )ClientReferralTxn ON ClientReferralTxn.ReferralClientID =RM.ClientID
				   order by rm.CreatedDate 

	 select * from @JobListFinal 			    
      select @SMSLink = 'Your'+@AlertName+'alert found'+Ltrim(RTrim(str(@JobCount)))+'New jobs today.Please open the link to view new jobs:'+@SiteUrl+'/SupportProvider/JobAlert';    
    
       SELECT     
          @IsSMS = IsSMS,    
          @IsEmail = IsEmail,    
       @IsBrowser = IsBrowser     
          from UserPreferredCommunicationTxn WITH(NOLOCK)     
       where UserID = @UserID and PreferredCommunicationID = 1;    

        IF(@JobCount > 0)    
           BEGIN  
              IF(@IsBrowser = 1)    
                 BEGIN    
              exec Usp_SC_supportProvider_I_Notification @UserID,67,@SupportProviderJobAlertID,@JobCount    
            END     
              IF(@IsEmail = 1)    
          BEGIN    
        
            DECLARE @EmailToCandidateID INT= 0;    
            DECLARE @EmailBodyReplace VARCHAR(MAX)=NULL    
            DECLARE @EmailBody VARCHAR(MAX)=NULL    
            DECLARE @TableHTML VARCHAR(MAX)='';    
            SELECT @EmailBody = Body from [TenantTemplateTxn] WITH(NOLOCK) where Title='Jobseeker Alert Email'    
            SET @EmailBodyReplace =@EmailBody    
            

						 
		DECLARE @tblJobs AS TABLE    
       (ID INT IDENTITY(1, 1),
	    RequirementID int, 
		JobTitleText VARCHAR(100),
        Location VARCHAR(100),    
        RemoteOptionType VARCHAR(100),    
        Duration VARCHAR(100),    
        JobTypeText VARCHAR(100),    
		DepartmentName VARCHAR(100) );

			Insert into @tblJobs
				(RequirementID,
				JobTitleText,  
				Location,    
				RemoteOptionType ,    
				Duration,    
				JobTypeText,    
				DepartmentName)
			select Top 3 
				RequirementID,
				JobTitleText,
				Location,    
				RemoteOptionType ,    
				Duration,    
				JobTypeText,    
				DepartmentName 
		    from @JobListFinal  

		select @JobMax = count(1) from @tblJobs

		Declare @tempRequirementID VARCHAR(100) =null; 
		Declare @tempLocation VARCHAR(100) =null; 
		Declare @tempJobTitleText VARCHAR(100) =null;  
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
               '<a style="text-decoration: none;" href="'+@SiteUrl+'/SupportProvider/login?ReturnUrl=/SupportProvider/Jobs/Detail?id='+dbo.AESEncrypt(dbo.UrlEncode(LTRIM(RTRIM(STR(@tempRequirementID)))))+  
                +'%26screen='+dbo.AESEncrypt(dbo.UrlEncode('email'))+'">  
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
           SET @EmailBodyReplace = REPLACE(@EmailBodyReplace, '#JobAlertJobs#',ISNULL(@SiteUrl+'/SupportProvider/login?ReturnUrl=/SupportProvider/JobAlert?id='+LTRIM(RTRIM(STR(@SupportProviderJobAlertID))),''));    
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
			    delete from #AssociateClient  
			    delete from @JobListFinal 
				 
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
	drop table #AssociateClient           
   END TRY    
  BEGIN CATCH       
   EXEC uspErrorHandling;    
  END CATCH;    
END

GO

