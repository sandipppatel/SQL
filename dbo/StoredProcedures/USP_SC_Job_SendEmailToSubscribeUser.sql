
CREATE PROCEDURE [dbo].[USP_SC_Job_SendEmailToSubscribeUser]  
-- =============================================  
-- Author:  Jaimin Patel.  
-- Create date: 23-01-2025  
-- Description: Make JobCollection Email To sent subscribe user  
-- Parameters : Exec [USP_SC_Job_SendEmailToSubscribeUser]  
-- =============================================  
--declare  
@SubscribeScoreID INT = 0,  
@IsInstantEmail INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             -- SET NOCOUNT ON added to prevent extra result sets from  
             SET NOCOUNT ON;  
			 Declare @Talentarborcdn varchar(max) = '',@TalentarborcdnId varchar(max) = '';
			 SET  @TalentarborcdnId = (Select KeyValue from AppConfig where KeyText = 'TalentarborcdnTemplate')
			 SET @Talentarborcdn = (SELECT ViewContent  
                     FROM ViewMaster WITH (NOLOCK)    
                     WHERE ViewID = @TalentarborcdnId)
			SET @Talentarborcdn = REPLACE(@Talentarborcdn,'#link-mail-image#','https://tamoon.rangamgroup.com/Themes/ElevanceHealth/mail-images')
			SET @Talentarborcdn = REPLACE(@Talentarborcdn,'#link-privacy-policy#','https://tamoon.rangamgroup.com/privacy-policy')
			SET @Talentarborcdn = REPLACE(@Talentarborcdn,'#link-terms#','https://tamoon.rangamgroup.com/terms-of-use')
			SET @Talentarborcdn = REPLACE(@Talentarborcdn,'#link-contact#','https://tamoon.rangamgroup.com/contact-us')
             DECLARE @time TIME= CAST(GETDATE() AS TIME), @Posttime TIME= DATEADD(MINUTE, -15, GETDATE()) ;  
      
             --Select CAST('07:00 AM' as Time) , @Posttime, @time  
  
             IF OBJECT_ID('tempdb..#TempSubscribeScore') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempSubscribeScore;  
                 END;  
  
             SELECT ROW_NUMBER() OVER(ORDER BY SS.SubscribeScoreID) SrNo,  
                    SS.SubscribeScoreID,  
                    SS.JobScrapingCompanyID AS SAClientID,  
                    --JSC.Company,  
    Company = CASE WHEN SS.SourceID = 1 THEN JSC.ClientName   
      WHEN SS.SourceID = 2 THEN (SELECT ClientName FROM ClientMaster WITH(NOLOCK)   
       where IsActive = 1 AND ClientID = SS.JobScrapingCompanyID) ELSE JSC.ClientName END,  
                    SS.EmailTo,  
                    SS.JAIScore,  
                    SS.LAIScore,  
                    ss.NoofJobs,  
     SS.[SourceID]  
             INTO #TempSubscribeScore  
             FROM SubscribeScore SS WITH (NOLOCK) --LEFT JOIN ClientMaptoScrapingCompany CLMap WITH (NOLOCK) ON CLMap.ClientID = SS.ClientID  
                 -- LEFT JOIN JobScrapingCompany JSC WITH (NOLOCK) ON JSC.JobScrapingCompanyID = SS.JobScrapingCompanyID  
     LEFT JOIN ClientMaster JSC WITH (NOLOCK) ON JSC.ClientID = SS.JobScrapingCompanyID  
             WHERE ((@IsInstantEmail = 0 AND @SubscribeScoreID = 0 AND CAST([Time] AS TIME) BETWEEN @Posttime AND @time)  
      OR (@IsInstantEmail = 1 AND @SubscribeScoreID > 0 AND SS.SubscribeScoreID = @SubscribeScoreID))  
                   AND SS.IsActive = 1  
                   AND SS.IsSubscribed = 1;
  
  
             --Select * from #TempSubscribeScore  
             DECLARE @min INT = 1, @max INT = 0;  

-- Get the maximum Srno value from #TempSubscribeScore
SELECT @max = MAX(Srno)  
FROM #TempSubscribeScore;  

-- Debugging the value of @max
--PRINT 'Max Srno: ' + CAST(@max AS VARCHAR);

-- Start the loop from @min to @max
WHILE @min <= @max  
BEGIN  
    DECLARE @SAClientID INT = 0, 
            @Company VARCHAR(510) = '', 
            @EmailTo VARCHAR(500) = '', 
            @JAIScore INT = 0, 
            @LAIScore INT = 0, 
            @NoofJobs INT = 0, 
            @jobCollectionBody VARCHAR(MAX) = '', 
            @jobCollectionMainBody VARCHAR(MAX) = '', 
            @BodyTitle VARCHAR(500) = '', 
            @TotalMatchingJobs INT = 0, 
            @SSID INT = 0, 
            @SourceID INT = 0;  

    -- Select values from #TempSubscribeScore for the current Srno
    SELECT 
        @SAClientID = SAClientID,  
        @Company = Company,  
        @EmailTo = EmailTo,  
        @JAIScore = JAIScore,  
        @LAIScore = LAIScore,  
        @SSID = SubscribeScoreID,  
        @NoofJobs = 5,  -- Always send 5 jobs
        @SourceID = SourceID  
    FROM #TempSubscribeScore  
    WHERE Srno = @min;
    -- Select the variables to check their values
    --SELECT @SAClientID AS SAClientID, @Company AS Company;

    -- Increment @min to process the next record
    SET @min = @min + 1;
--END
                     SELECT @jobCollectionBody = ViewContent  
                     FROM ViewMaster WITH (NOLOCK)  
                     WHERE ViewID = 2999;  
  
                     SELECT @jobCollectionMainBody = ViewContent  
                            --@BodyTitle = TemplateTitle  
                            --@BodyTitle = CONCAT(@Company, ' - Direct Hire Report')--TemplateTitle  
                     FROM ViewMaster WITH (NOLOCK)  
                     WHERE ViewID = 3000;
	  
  
      DECLARE @WebSiteUrl VARCHAR(150)= '';  
      DECLARE @CreateJobBody VARCHAR(MAX)= '',@CntJobs INT= 0,@CreateJobBodyScore VARCHAR(MAX)= '';  
  
        IF OBJECT_ID('tempdb..#TempJobs') IS NOT NULL  
                         BEGIN  
                             DROP TABLE #TempJobs;  
                         END;  
                     IF OBJECT_ID('tempdb..#TempJVID') IS NOT NULL  
                         BEGIN  
                             DROP TABLE #TempJVID;  
                         END;  
  
                     CREATE TABLE #TempJVID(jvid VARCHAR(200));  
                     CREATE TABLE #TempJobs(Srn int,JobCollectionID int, jvid VARCHAR(200), LAI decimal(5,2), JAI decimal(5,2), SACandidateMachedCount INT );  
  
  
      --DECLARE @SAURLName VARCHAR(100) = '';  
      DECLARE @SAURLName VARCHAR(100)=  
                     (  
                         SELECT URLName  
                         FROM WebsiteURL WITH (NOLOCK)  
                         WHERE URLID = 4  
                     );
  
      IF EXISTS(Select 1 from SourceMaster WITH(NOLOCK) WHERE SourceID = @SourceID and SourceID = 1)  
      BEGIN  
      SET @BodyTitle = CONCAT(@Company, ' - Direct Hire Report')--TemplateTitle  
      INSERT INTO #TempJobs(Srn,JobCollectionID,jvid,LAI,JAI,SACandidateMachedCount)  
      SELECT ROW_NUMBER() OVER(ORDER BY SC.PAI DESC,  
                                                       SC.LAI DESC,  
                                                       JC.JobCollectionID) Srn,  
                            JC.JobCollectionID,  
                            JC.JVID,  
                            ISNULL(SC.LAI, 0) AS LAI,  
                            ISNULL(SC.PAI, 0) AS JAI,  
       SACandidateMachedCount = (Select Count(1) from ResumeMatch r WITH(NOLOCK) where JC.JobCollectionID = r.RequirementID And Score >= 10 and r.RequirementSourceID =  3)  
   
      FROM JobCollection JC WITH (NOLOCK)  
                          INNER JOIN JobCollectionScore SC WITH (NOLOCK) ON SC.JobCollectionID = JC.JobCollectionID  
      WHERE Client = @Company  
                           AND (((@LAIScore IS NULL  
                                  OR @LAIScore = 0)  
                                 AND 1 = 1)  
                                OR (SC.LAI >= @LAIScore))  
                           AND (((@JAIScore IS NULL  
                                  OR @JAIScore = 0)  
                                 AND 1 = 1)  
                                OR (SC.PAI >= @JAIScore))  
                           AND NOT EXISTS  
        (  
         SELECT 1  
         FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
         WHERE SSES.SenderEmail = @EmailTo  
            AND @SAClientID = SSES.JobScrapingCompanyID  
            AND SSES.JVID = JC.JVID  
        )  
                     ORDER BY SACandidateMachedCount DESC, SC.PAI DESC,  
                              SC.LAI DESC   
                     OFFSET 0 ROWS FETCH NEXT @NoofJobs ROWS ONLY;  
  
      SELECT @CntJobs = COUNT(0)   
                     FROM JobCollection JC WITH (NOLOCK)  
                          INNER JOIN JobCollectionScore SC WITH (NOLOCK) ON SC.JobCollectionID = JC.JobCollectionID  
                     WHERE Client = @Company  
                           AND (((@LAIScore IS NULL  
                                  OR @LAIScore = 0)  
                                 AND 1 = 1)  
                                OR (SC.LAI >= @LAIScore))  
                           AND (((@JAIScore IS NULL  
                                  OR @JAIScore = 0)  
                                 AND 1 = 1)  
                                OR (SC.PAI >= @JAIScore))  
                           AND NOT EXISTS  
        (  
         SELECT 1  
         FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
         WHERE SSES.SenderEmail = @EmailTo  
            AND @SAClientID = SSES.JobScrapingCompanyID  
            AND SSES.JVID = JC.JVID  
        )  
                       
  
     -------------------------- SourceAbled direct employer jobs
                     DECLARE @Mm INT= 1, @Mx INT= 0;  
        
      DECLARE @URLName VARCHAR(100)=  
                     (  
                        SELECT URLName  
                         FROM WebsiteURL WITH (NOLOCK)  
                         WHERE URLID = 4  
                     );  
        
                     SELECT @WebSiteUrl = CONCAT(@URLName, 'Requirement/DisabilityJobDetails/')  
      , @SAURLName =  @URLName  
  
  
                     INSERT INTO #TempJVID  
      SELECT JVID  
                            FROM #TempJobs;  
  
     IF EXISTS(Select 1 from #TempJobs)  
        BEGIN  
        SELECT @Mx = MAX(SRN) FROM #TempJobs;  
        WHILE @Mm <= @Mx  
         BEGIN  
          --                             SELECT @CreateJobBody = CONCAT(@CreateJobBody, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@jobCollectionBody, '#JobTitle#', jc.JobTitle), '#JobLocation#', jc.Location), '#JobDescription#', CONCAT(CONVERT( VARCHAR(200), JC.JobDescription), ' ', '<a href="'+@WebSiteUrl+CAST(JC.JobCollectionID AS VARCHAR(15))+'" target="_blank" rel="noopener">More...   
          --</a>')), '#JAIScore#', CAST(t.JAI AS VARCHAR(5))), '#LAIScore#', CAST(t.LAI AS VARCHAR(5))))  
          SELECT @CreateJobBody = CONCAT(@CreateJobBody,   
          REPLACE(  
           REPLACE(  
           REPLACE(  
             REPLACE(  
               REPLACE(  
                 REPLACE(@jobCollectionBody, '#JobTitle#', jc.JobTitle)  
                , '#JobLocation#', jc.Location)  
              --, '#JobTitleUrl#', @WebSiteUrl+'?jcid='+dbo.UrlEncode(dbo.Encrypt(CAST(JC.JobCollectionID AS VARCHAR(15)), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256)))  
              --, '#JobTitleUrl#', @WebSiteUrl+'?jcid='+dbo.UrlEncode(dbo.AESEncrypt(CAST(JC.JobCollectionID AS VARCHAR(15)))))  
			  , '#JobTitleUrl#', '')  
            --, '#JobTitleUrl#', @WebSiteUrl+'?jcid='+dbo.AESEncrypt(CAST(JC.JobCollectionID AS VARCHAR(15))))  
            , '#JAIScore#', CAST(t.JAI AS VARCHAR(5)))  
          ,'#LAIScore#', CAST(t.LAI AS VARCHAR(5)))  
          ,'#TACandidateMachedCount#', CAST(T.SACandidateMachedCount as varchar(10)))  
          )  
          FROM JobCollection JC WITH (NOLOCK)  
            INNER JOIN #TempJobs T ON T.JobCollectionID = JC.JobCollectionID  
                 AND T.JVID = JC.JVID  
                 AND T.Srn = @Mm;  
          SET @mm = @Mm + 1;  
         END;  
  
                       SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', @CreateJobBody);  
  
       END  
       ELSE   
       BEGIN  
        SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', 'No record(s) found for ' + @Company + ' having JAI & LAI > 85');  
       END  
                       
                       
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#CurrentDate#', Convert(VARCHAR(25),Concat(datename(month,  GETDATE()),' ',DatePart(day,getdate()),', ', Year(getdate()) )) );  
  
                     SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#Noofmatchingjobs#', @CntJobs);  
                     SET @jobCollectionMainBody = REPLACE(REPLACE(REPLACE(@jobCollectionMainBody, '#JAIScore#', CAST(@JAIScore AS VARCHAR(5))), '#LAIScore#', CAST(@LAIScore AS VARCHAR(5))), '#AllSubscribers#', CONCAT(@URLName, 'Requirement/SubscribeScoreListDetailsData?id='+dbo.UrlEncode(dbo.AESEncrypt(@SSID))));  
                     --DECLARE @Param VARCHAR(100) = [dbo].[udf_EncryDecry] (CONCAT(@SAClientID , '&JS=' , @JAIScore , '&LS=', @LAIScore), 1)  
                     --SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#JobsLink#', (SELECT CONCAT(URLName, 'Requirement/DisabilityJobList?id=' , @SAClientID , '&JS=' , @JAIScore , '&LS=', @LAIScore, '&E=', @EmailTo,'&DT=', Replace(Convert(varchar(12), getdate(),106),' ', '-'),'&SR=', @Source ) FROM WebsiteURL WITH(NOLOCK) WHERE URLID = 4));  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#UnSubscribe#', @URLName + 'acknowledge/unsubscribefromsubscribescore?e=' + dbo.UrlEncode(dbo.AESEncrypt(@SSID)))  
                       
     DECLARE @SACLID VARCHAR(100), @JScore VARCHAR(100), @LScore VARCHAR(100), @E VARCHAR(300), @DtVal VARCHAR(200), @Src VARCHAR(100);  
                     --SET @SACLID = dbo.UrlEncode(dbo.Encrypt(@SAClientID, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     --SET @JScore = dbo.UrlEncode(dbo.Encrypt(@JAIScore, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     --SET @LScore = dbo.UrlEncode(dbo.Encrypt(@LAIScore, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     --SET @E = dbo.UrlEncode(dbo.Encrypt(@EmailTo, 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     --SET @DtVal = dbo.UrlEncode(dbo.Encrypt( Replace(Convert(varchar(12), getdate(), 106),' ','-'), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     --SET @Src = dbo.UrlEncode(dbo.Encrypt((CASE WHEN @SourceID = 1 THEN 'Direct Employer' WHEN @SourceID = 2 then 'SourcePros' END), 'rangam', 'sarkar', 'SHA1', 2, 'OFRna73m*aze01xY', 256));  
                     SET @SACLID = dbo.UrlEncode(dbo.AESEncrypt(@SAClientID))  
                     SET @JScore = dbo.UrlEncode(dbo.AESEncrypt(@JAIScore))  
                     SET @LScore = dbo.UrlEncode(dbo.AESEncrypt(@LAIScore))  
                     SET @E = dbo.AESEncrypt(@EmailTo)  
                     SET @DtVal = dbo.AESEncrypt( Replace(Convert(varchar(12), getdate(), 106),' ','-'))  
                     SET @Src = dbo.AESEncrypt((CASE WHEN @SourceID = 1 THEN 'Direct Employer' WHEN @SourceID = 2 then 'SourcePros' END))  
  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#JobsLink#',  
      (  
      SELECT CONCAT(URLName, 'Requirement/DisabilityJobList?idV=', @SACLID, '&JS=', @JScore, '&LS=', @LScore, '&E=', @E, '&DT=', @DtVal, '&SR=', @Src)  
      FROM WebsiteURL WITH (NOLOCK)  
      WHERE URLID = 4  
      ));  
  
     SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#SiteUrl#',  
                                                         (  
                                                             SELECT URLName  
                                                             FROM WebsiteURL WITH (NOLOCK)  
                                                             WHERE URLID = 4  
                                                         ));  
      
  
     SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#LogoURL#','https://tamoon.rangamgroup.com/imgs/Logo.svg')  
     SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#WebURL#','')  
     SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#WebTitle#','TalentArbor')  
  
       
     END  
      ELSE IF EXISTS(Select 1 from SourceMaster WITH(NOLOCK) WHERE SourceID = @SourceID and SourceID = 2)  
      BEGIN  ------------------  SourcePros Jobs   	  
      SET @BodyTitle = CONCAT(@Company, ' - Contingent - Accessibility jobs : Daily report')--TemplateTitle  
      select @LAIScore,@JAIScore,@NoofJobs,@SAClientID,@EmailTo;
      INSERT INTO #TempJobs(Srn,JobCollectionID,jvid,LAI,JAI,SACandidateMachedCount)  
      SELECT ROW_NUMBER() OVER(ORDER BY AAI DESC,TAI DESC,RM.RequirementID  ) SrN,  
        RM.RequirementID as JobCollectionID,  
        RM.RequirementCode AS JVID,  
        ISNULL(TAI,0) as LAI ,   
        ISNULL(AAI,0) AS JAI,  
        --Count(1) Over() NoofJobs,  
        SACandidateMachedCount = (Select Count(1) from ResumeMatch r WITH(NOLOCK) where RM.RequirementID = r.RequirementID And Score >= 60)  
        FROM RequirementMaster RM WITH (NOLOCK)  
        INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
        INNER JOIN RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
        WHERE RST.Statusid  in (1,6,11)and  
         RM.ClientID = @SAClientID  
        AND RI.TAI >= @LAIScore and AAI >= @JAIScore  
        AND NOT EXISTS  
         (  
          SELECT 1  
          FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
          WHERE SSES.SenderEmail = @EmailTo  
             AND @SAClientID = SSES.JobScrapingCompanyID  
             AND SSES.JVID = RM.RequirementCode  
         )  
      ORDER BY SACandidateMachedCount DESC, AAI DESC,  
       TAI DESC   
       OFFSET 0 ROWS FETCH NEXT @NoofJobs ROWS ONLY;
	  
      SELECT @CntJobs = COUNT(0)   
      FROM RequirementMaster RM WITH (NOLOCK)  
        INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
        INNER JOIN RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
        WHERE RST.Statusid  in (1,6,11)and  
         RM.ClientID = @SAClientID  
        AND RI.TAI >= @LAIScore and AAI >= @JAIScore  
        AND NOT EXISTS  
         (  
          SELECT 1  
          FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
          WHERE SSES.SenderEmail = @EmailTo  
             AND @SAClientID = SSES.JobScrapingCompanyID  
             AND SSES.JVID = RM.RequirementCode  
         ) 
		 --
      INSERT INTO #TempJVID  
      SELECT JVID FROM #TempJobs;  
  
      DECLARE @Mm1 INT= 1, @Mx1 INT= 0,@jobtitle varchar(100) = '',@address varchar(100) = '', @SACandidateMachedCount int = 0  
      SELECT @WebSiteUrl = ''  
      --DECLARE @CreateJobBody VARCHAR(MAX)= '', @CntJobs int = 0 ;
       IF EXISTS(Select 1 from #TempJobs)  
        BEGIN  
  
        SELECT @Mx1 = MAX(Srn) FROM #TempJobs;  
        WHILE @Mm1 <= @Mx1  
        BEGIN  
        SELECT @CreateJobBody = CONCAT(@CreateJobBody,
		REPLACE(
		REPLACE(
		REPLACE(
        REPLACE(  
        REPLACE(  
          REPLACE(  
            REPLACE(  
              REPLACE(  
                REPLACE(  
                  REPLACE(@jobCollectionBody, '#JobTitle#', JT.JobTitleText)
                 , '#JobLocation#', AD.MainAddress)  
                , '#JobDescription#', CONVERT( VARCHAR(50), RM.RequirementJobDescription))  
             --,'#JobTitleUrl#', @WebSiteUrl + CAST(RM.RequirementID AS VARCHAR(15)))   
			 ,'#JobTitleUrl#', '')
           , '#JAIScore#', CAST(t.JAI AS VARCHAR(10)))  
         , '#LAIScore#', CAST(t.LAI AS VARCHAR(10)))  
         ,'#SACandidateMachedCount#', CAST(T.SACandidateMachedCount as varchar(10)) )
		 ,'#CurrentDate#', Convert(VARCHAR(25),Concat(datename(month,  GETDATE()),' ',DatePart(day,getdate()),', ', Year(getdate()) )) )
		 ,'#Noofmatchingjobs#', @CntJobs)
		 ,'#WebTitle#', 'TalentArbor')		 
         )
        FROM RequirementMaster RM WITH (NOLOCK)  
         INNER JOIN #TempJobs T ON T.JobCollectionID = RM.RequirementID  
         INNER JOIN JobTitleMaster JT WITH(NOLOCK) ON RM.JobtitleID = JT.JobtitleID  
         INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID  
         INNER JOIN [Beta_vw_AddressDetail] AD WITH(NOLOCK) ON RL.AddressID = AD.AddressID  
          WHERE T.Srn = @Mm1;  

		 SET @jobtitle =  (select JT.JobTitleText FROM RequirementMaster RM WITH (NOLOCK)  
         INNER JOIN #TempJobs T ON T.JobCollectionID = RM.RequirementID  
         INNER JOIN JobTitleMaster JT WITH(NOLOCK) ON RM.JobtitleID = JT.JobtitleID 
          WHERE T.Srn = @Mm1);

		  SET @address =  (Select AD.MainAddress FROM RequirementMaster RM WITH (NOLOCK)  
         INNER JOIN #TempJobs T ON T.JobCollectionID = RM.RequirementID
         INNER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID  
         INNER JOIN [Beta_vw_AddressDetail] AD WITH(NOLOCK) ON RL.AddressID = AD.AddressID  
          WHERE T.Srn = @Mm1);

		  SET @SACandidateMachedCount = (Select T.SACandidateMachedCount FROM RequirementMaster RM WITH (NOLOCK)  
          INNER JOIN #TempJobs T ON T.JobCollectionID = RM.RequirementID  WHERE T.Srn = @Mm1);
        SET @Mm1 = @Mm1 + 1; 

		
		
        END;
        SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', @CreateJobBody);
		
       END  
      ELSE   
       BEGIN  
        SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#EmailBody#', 'No record(s) found for ' + @Company + ' having JAI & LAI > 85');  
       END  
      
	  SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#JobsLink#', 'https://tamoon.rangamgroup.com/TalentManagement/Requirement/GetAll')  
  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#CurrentDate#', Convert(VARCHAR(25),Concat(datename(month,  GETDATE()),' ',DatePart(day,getdate()),', ', Year(getdate()) )) );  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody, '#Noofmatchingjobs#', @CntJobs);  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#UnSubscribe#', '')  
        
        
      SET @jobCollectionMainBody = REPLACE(REPLACE(REPLACE(@jobCollectionMainBody, '#JAIScore#', CAST(@JAIScore AS VARCHAR(5))), '#LAIScore#', CAST(@LAIScore AS VARCHAR(5))), '#AllSubscribers#', CONCAT(@SAURLName, ''));  
  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#LogoURL#','https://tamoon.rangamgroup.com/imgs/Logo.svg')  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#WebURL#','' )  
      SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#WebTitle#','TalentArbor' )
	  SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#JobTitle#',@jobtitle )
	  SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#JobLocation#',@address )
	  SET @jobCollectionMainBody = REPLACE(@jobCollectionMainBody,'#SACandidateMachedCount#',CAST(@SACandidateMachedCount as varchar(10)) )

	  
	  SET @Talentarborcdn = REPLACE(@Talentarborcdn,'#RENDER-BODY#',@jobCollectionMainBody)

     END
  
  
                     IF EXISTS  
                     (  
                         SELECT 1  
                         FROM #TempJVID  
                     )  
                         BEGIN  
						 
                             DECLARE @ID INT= 0;  
                             INSERT INTO EmailToCandidate  
                             (FromEmailID,  
                              EmailTo,  
                              EmailSubject,  
                              EmailBody,  
                              EmailSentDate,  
                              EmailSentTypeID,  
                              RequirementID,  
                              UserID,  
                              CompanyID,  
                              UserTypeID,  
                              IsSecureEmail  
                             )  
                                    SELECT 1,  
                                           @EmailTo,  
                                           @BodyTitle,  
                                           @Talentarborcdn,  
                                           GETDATE(),  
                                           1,  
                                           NULL,  
                                           1,  
                                           1,  
                                           1,  
                                           0;  
                             SET @ID = IDENT_CURRENT('EmailToCandidate');  
                             EXEC [dbo].[usp_IU_Replica_EmailToCandidate]  
                                  @ID;  
                             INSERT INTO SubscribeScoreEmailSentDetail  
                             (JobScrapingCompanyID,  
                              SenderEmail,  
                              JVID,  
                              CreatedDate,  
                              ClientID  
                             )  
                                    SELECT @SAClientID,  
                                           @EmailTo,  
                                           JVID,  
                                           GETDATE(),  
                                           @SAClientID  
                                    FROM #TempJVID;  
                         END;  
                     SET @min = @min + 1;  
     DROP TABLE #TempJobs;  
                 DROP TABLE #TempJVID;  
  
                 END;  
       
    DROP TABLE #TempSubscribeScore;  
  
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
         END CATCH;  
     END;

GO

