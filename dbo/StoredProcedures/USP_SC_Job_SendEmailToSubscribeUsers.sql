CREATE PROCEDURE[USP_SC_Job_SendEmailToSubscribeUsers]  
-- =============================================  
-- Author:  vishakha Thorave  
-- Create date: 17-12-2020  
-- Description: MAke JobCollection Email To sent subscribe user  
-- Parameters : Exec [USP_SC_Job_SendEmailToSubscribeUsers] 21,1  
-- =============================================  
@SubscribeScoreID INT = 0,  
@IsInstantEmail INT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
             DECLARE @time TIME= CAST(GETDATE() AS TIME), @Posttime TIME= DATEADD(MINUTE, -15, GETDATE()) ;  
  
             IF OBJECT_ID('tempdb..#TempSubscribeScore') IS NOT NULL  
                 BEGIN  
                     DROP TABLE #TempSubscribeScore;  
                 END;  
  
             SELECT ROW_NUMBER() OVER(ORDER BY SS.SubscribeScoreID) SrNo,  
                    SS.SubscribeScoreID,  
                    SS.JobScrapingCompanyID AS SAClientID,  
                    --JSC.Company,  
    Company = CASE WHEN SS.SourceID = 1 THEN JSC.Company   
      WHEN SS.SourceID = 2 THEN (SELECT ClientName FROM TalentArbor.dbo.ClientMaster WITH(NOLOCK)   
       where CompanyID = 1 AND IsActive = 1 AND ClientID = SS.JobScrapingCompanyID) ELSE JSC.Company END,  
                    SS.EmailTo,  
                    SS.JAIScore,  
                    SS.LAIScore,  
                    ss.NoofJobs,  
     SS.[SourceID]  
             INTO #TempSubscribeScore  
             FROM SubscribeScore SS WITH (NOLOCK)   
                  LEFT JOIN JobScrapingCompany JSC WITH (NOLOCK) ON JSC.JobScrapingCompanyID = SS.JobScrapingCompanyID  
             WHERE ((@IsInstantEmail = 0 AND @SubscribeScoreID = 0 AND CAST([Time] AS TIME) BETWEEN @Posttime AND @time)  
      OR (@IsInstantEmail = 1 AND @SubscribeScoreID > 0 AND SS.SubscribeScoreID = @SubscribeScoreID))  
                   AND SS.IsActive = 1  
                   AND SS.IsSubscribed = 1;  
  
             DECLARE @min INT= 1, @max INT= 0;  
             SELECT @max = MAX(Srno)  
             FROM #TempSubscribeScore;  
             WHILE @min <= @max  
                 BEGIN  
                     DECLARE @SAClientID INT= 0, @Company VARCHAR(510)= '', @EmailTo VARCHAR(500)= '', @JAIScore INT= 0,   
      @LAIScore INT= 0, @NoofJobs INT= 0, @jobCollectionBody VARCHAR(MAX)= '',   
      @jobCollectionMainBody VARCHAR(MAX)= '', @BodyTitle VARCHAR(500)= '', @TotalMatchingJobs INT= 0,   
      @SSID INT= 0, @SourceID INT = 0;  
  
                     SELECT @SAClientID = SAClientID,  
                            @Company = Company,  
                            @EmailTo = EmailTo,  
                            @JAIScore = JAIScore,  
                            @LAIScore = LAIScore,  
                            @SSID = SubscribeScoreID,  
                            @NoofJobs = 5,   
       @SourceID = [SourceID]  
                     FROM #TempSubscribeScore  
                     WHERE SrNo = @min;  
                    
      DECLARE @CreateJobBody VARCHAR(MAX)= '',@CntJobs INT= 0;  
  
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
  
  
      --IF EXISTS(Select 1 from SourceMaster WITH(NOLOCK) WHERE SourceID = 0)  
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
       0 as  SACandidateMachedCount  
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
                     ORDER BY SC.PAI DESC,  
                              SC.LAI DESC,  
                              JC.JobCollectionID  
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
                       
                    declare @body varchar(max)  
  
             --    Create the body  
                 SET @jobCollectionMainBody =  (SELECT CONVERT(NVARCHAR(MAX), (SELECT  
                      (  
                         SELECT   
                    Srn as td,JobCollectionID as td,jvid as td,LAI as td,JAI as td,SACandidateMachedCount as td  
                     FROM #TempJobs  
                    FOR XML RAW('tr'), ELEMENTS, TYPE  
                     ) AS 'tbody'  
                     FOR XML PATH(''), ROOT('table'))));  
  
                     INSERT INTO #TempJVID  
      SELECT JVID  
                            FROM #TempJobs;  
  
      
                       
                      
     END  
     -- ELSE IF EXISTS(Select 1 from SourceMaster WITH(NOLOCK) WHERE SourceID = @SourceID and SourceID = 2)  
     -- BEGIN  ------------------  TalentArbor Jobs   
     -- SET @BodyTitle = CONCAT(@Company, ' - Contingent - Accessibility jobs : Daily report')--TemplateTitle  
        
     -- INSERT INTO #TempJobs(Srn,JobCollectionID,jvid,LAI,JAI,SACandidateMachedCount)  
     -- SELECT ROW_NUMBER() OVER(ORDER BY AAI DESC,TAI DESC,RM.RequirementID  ) SrN,  
     --   RM.RequirementID as JobCollectionID,  
     --   RM.RequirementCode AS JVID,  
     --   ISNULL(TAI,0) as LAI ,   
     --   ISNULL(AAI,0) AS JAI,  
     --   --Count(1) Over() NoofJobs,  
     --   SACandidateMachedCount = 0 -- (Select Count(1) from [TalentArbor].dbo.ResumeMatch r WITH(NOLOCK) where RM.RequirementID = r. RequirementID And Score >= 60)  
     --   FROM TalentArbor.dbo.RequirementMaster RM WITH (NOLOCK)  
     --   INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
     --   INNER JOIN TalentArbor.dbo.RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
     --   WHERE RST.Statusid  in (1,6,11)and  
     --    RM.ClientID = @SAClientID  
     --   AND RI.TAI >= @LAIScore and AAI >= @JAIScore  
     --   AND NOT EXISTS  
     --    (  
     --     SELECT 1  
     --     FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
     --     WHERE SSES.SenderEmail = @EmailTo  
     --        AND @SAClientID = SSES.JobScrapingCompanyID  
     --        AND SSES.JVID = RM.RequirementCode  
     --    )  
     -- ORDER BY AAI DESC,  
     --  TAI DESC,  
     --  RM.RequirementID   
     --  OFFSET 0 ROWS FETCH NEXT @NoofJobs ROWS ONLY;  
  
     -- SELECT @CntJobs = COUNT(0)   
     -- FROM TalentArbor.dbo.RequirementMaster RM WITH (NOLOCK)  
     --   INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID   
     --   INNER JOIN TalentArbor.dbo.RequirementIndicator RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID   
     --   WHERE RST.Statusid  in (1,6,11)and  
     --    RM.ClientID = @SAClientID  
     --   AND RI.TAI >= @LAIScore and AAI >= @JAIScore  
     --   AND NOT EXISTS  
     --    (  
     --     SELECT 1  
     --     FROM SubscribeScoreEmailSentDetail SSES WITH (NOLOCK)  
     --     WHERE SSES.SenderEmail = @EmailTo  
     --        AND @SAClientID = SSES.JobScrapingCompanyID  
     --        AND SSES.JVID = RM.RequirementCode  
     --    )  
  
     -- INSERT INTO #TempJVID  
     -- SELECT JVID FROM #TempJobs;   
             
     --END  
                     
  
                     --IF EXISTS  
                     --(  
                     --    SELECT 1  
                     --    FROM #TempJVID  
                     --)  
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
                                           @jobCollectionMainBody,  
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

