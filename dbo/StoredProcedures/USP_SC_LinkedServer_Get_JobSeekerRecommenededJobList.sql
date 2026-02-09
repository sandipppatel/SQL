USE [TalentArbor] ----Staging
GO
/****** Object:  StoredProcedure [dbo].[USP_SC_LinkedServer_Get_JobSeekerRecommenededJobList]    Script Date: 09-02-2026 16:28:38 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER PROCEDURE [dbo].[USP_SC_LinkedServer_Get_JobSeekerRecommenededJobList]                       
/*                                
 =============================================================                 
Author   : Vishakha thorave                                
Created date : 25th April 2022                                
Description  : Get candidate Profile                                                       
Parameter  :     
            EXEC [USP_SC_LinkedServer_Get_JobSeekerRecommenededJobList]     
                    @LinkID     = 0,    
                    @ZipCode    = '43001',    
                    @Keywords   = '"develop a database" OR "dev" OR "sel relays" OR "FEA MakeVC" OR "Version Control (Git)" OR "User Experience (UX) Design" OR "collaboration" OR "UI/UX Design" OR "Spring Framework" OR "restful apis" OR "react" OR "JavaSc
  
ript" OR "Java" OR "HTML" OR "CSS" OR "SeaChange Server" OR "agile methodologies"',    
                    @CountryID  = 1    
----------------------------                    
Changes History                                
SRNo   Date           User           Description                                
1)      14-11-2022      Suchit       Total Count and Othre required fields Added                      
2)      08-06-2025   Sandip patel  Added IsOnet column to check if the job is ONET recommended or not.                    
3)      08-07-2025   Sandip Patel  Job Seeker Recommendations should be sorted by Job Activity date. CAB - 11932                   
4)      12-08-2025   Sunil Jadhav  added OPTION (MAXRECURSION 0); to avoid RECURSION 100 limt error           
5)      05-02-2026   Sunil Jadhav  updated the logic for Job collection Jobs search related to both Location and FullText     
6)      27-01-2026   Sandip Patel  Copy of USP_SC_Get_JobSeekerRecommenededJobList. Use @LinkID istead of @CandidateID    
7)      06-02-2026   Sandip Patel  Add three input Parameters due to Zipcode and Skill set should be get from RangamWorks db directly.    
8)      09-02-2026   Sandip Patel  Add logic for Mile 15 to 30 if records fetched less then 6 then increase mile 15 to 30.     
9)      09-02-2026   Haresh Kyada  remove job scrap date and replace it with created date from jobcollection table  
DECLARE                    
-- =============================================       
-- */      
@PageNo             INT = 1,                      
@PageSize           INT = 10,                      
@LinkID             varchar(255) =  '', --'B871C3CC-64EF-481F-9239-82D08EE6FB22',    
@JobActivityTypeID  INT = 5,    
@ZipCode            varchar(20) =   '', --  '43201',    
@Keywords           varchar(4000) =   '', -- '"Operator." OR " Java" OR " Python"',    
@CountryID          INT = 1    
 AS                  
BEGIN                      
 BEGIN TRY                                                      
  SET NOCOUNT ON;                      
                           
  DECLARE @OnetID INT,  @CompanyID  int  = 0 , @MileCount int = 0               
  DECLARE @Miles INT = 15 -- limites jobs under 15 miles because in 1000 mile lakh of job displays                      
  SELECT                      
   @OnetID = KeyValue                      
  FROM Appconfig WITH(NOLOCK)                     
  WHERE KeyText = 'JobType.Onet.Recommendation'                      
                      
  DECLARE @FirstRecord INT                      
  SET @FirstRecord = (@PageNo - 1) * @PageSize;                      
                      
  DROP TABLE IF EXISTS #CandidateList;                
  CREATE TABLE #CandidateList (                
    CandidateID INT );               
      
      
  INSERT INTO #CandidateList(CandidateID)        
  Select CandidateID from CandidateMaster CM With(NOLOCK) Where LinkID =  @LinkID ;        
      
  DROP TABLE IF EXISTS #OnetJobsList;                      
  CREATE TABLE #OnetJobsList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, CreatedDate datetime, SourceID INT, TotalCount INT, IsOnet INT   )                 
      
      INSERT INTO #OnetJobsList (RequirementID, CreatedDate, SourceID,IsOnet)    
                  SELECT  Onet1.RequirementID, Onet1.JobActivityDate as CreatedDate , 1 as SourceID , 1 as  IsOnet       
                         FROM CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)       
                            INNER JOIN RequirementStatusTxn CTE WITH(NOLOCK) ON Onet1.RequirementID = CTE.RequirementID          
                        WHERE StatusID = 1       
                            AND Onet1.CandidateID in (Select CandidateID from #CandidateList)                      
                            AND Onet1.JobActivityTypeID =  @OnetID                      
                            AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)      
                            AND Onet1.RequirementID is not null and Onet1.JobcollectionID is null      
                  UNION ALL         
                  SELECT  Onet2.JobcollectionID RequirementID, Onet2.JobActivityDate as CreatedDate , 2 as SourceID , 1 as  IsOnet       
                         FROM CandidateRequirementActivityTxn Onet2 WITH (NOLOCK)       
                            INNER JOIN  vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK)          
                                    ON JC.JobCollectionID = Onet2.JobcollectionID      
                         Where Onet2.CandidateID in (Select CandidateID from #CandidateList)                      
                            AND Onet2.JobActivityTypeID =  @OnetID                      
                            AND (Onet2.IsActive = 1 OR Onet2.IsActive IS NULL)      
                            AND Onet2.RequirementID is  null and Onet2.JobcollectionID is not null                 
                  
    
    
    
        IncreaseMile:    
    
        DROP TABLE IF EXISTS #FinalRequirementList;                      
        CREATE TABLE #FinalRequirementList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, SourceID INT, TotalCount INT, IsOnet INT   )                 
              
            -- Select count(1) from #OnetJobsList    
              IF (Select count(1) from #OnetJobsList) >= 10     
                    AND (@Keywords IS NULL OR @Keywords = '""' OR @Keywords = '')    
                    AND (@ZipCode IS NOT NULL AND @ZipCode <> '')    
               BEGIN        
             --   Select 'aaaaaaaaaaaaaaaaaaaaaa'    
               INSERT INTO #FinalRequirementList(RequirementID, SourceID, TotalCount, IsOnet)                
                 Select RequirementID, SourceID, Count(1) Over() TotalCount, IsOnet                  
                    FROM #OnetJobsList ORDER BY IsOnet desc, CreatedDate DESC                  
                    OFFSET @FirstRecord Rows                        
                    FETCH NEXT @PageSize Rows ONLY                        
                    OPTION (RECOMPILE);         
    
                GOTO OnetJobsOnly;    
              END    
    
                          
             
          IF @ZipCode is null OR @ZipCode = ''    
          BEGIN           
            --Select 0, @ZipCodeID as ZipCodeID;    
            Return;              
          END           
      
    
       
       
    
   DECLARE @CNT INT = 1, @JC_CNT INT  = 1       
    -----------------------------------------------------                  
    -- Filter Rangam Requirements    
    -----------------------------------------------------             
    
   DROP TABLE IF EXISTS #BasicSearchRequirement;              
   CREATE TABLE #BasicSearchRequirement (              
   RequirementID INT, ID INT );       
                      
   INSERT INTO #BasicSearchRequirement(RequirementID, ID)                      
   SELECT CTE.RequirementID, @CNT                     
   FROM RequirementMaster RM WITH(NOLOCK)                      
        INNER JOIN RequirementStatusTxn CTE WITH(NOLOCK) ON RM.RequirementID = CTE.RequirementID          
   WHERE StatusID = 1                      
        AND NOT EXISTS(SELECT 1                      
            FROM Selection S WITH (NOLOCK)                      
            WHERE S.CandidateID in (Select CandidateID from #CandidateList)                   
            AND S.RequirementID = CTE.RequirementID)                      
                      
    -----------------------------------------------------                  
    -- Filter job collections                  
    -----------------------------------------------------                  
    DROP TABLE IF EXISTS #AllJobColls;                  
    CREATE TABLE #AllJobColls (JobCollectionID INT, CNT int );               
                      
    
                     
      IF (@ZipCode IS NOT NULL AND @ZipCode <> '')                      
      BEGIN                    
                   
         DECLARE @HighLatitude DECIMAL(9,6)                      
              ,@LowLatitude DECIMAL(9,6)                        
              ,@HighLongitude DECIMAL(9,6)                         
              ,@LowLongitude DECIMAL(9,6)                        
              ,@StartLatitude DECIMAL(9,6)                        
              ,@StartLongitude DECIMAL(9,6)                        
              ,@LatitudeRange DECIMAL(9,6)                        
              ,@LongitudeRange DECIMAL(9,6)                   
                      
       SELECT                      
           @StartLatitude = Latitude                      
          ,@StartLongitude = Longitude    
       FROM [dbo].[Beta_vw_ZipcodeDetail]  WITH (NOLOCK)                      
       WHERE ZIPCode  = @ZipCode AND @CountryID = CountryID                   
                      
   SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)                      
   SET @LatitudeRange = @Miles / 69.045454545454545454545454545455                      
   SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991)                      
   SET @LowLatitude = 2 * @StartLatitude - @HighLatitude                      
   SET @HighLongitude = (@StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165))))                      
   SET @LowLongitude = 2 * @StartLongitude - @HighLongitude                      
                      
    DROP TABLE IF EXISTS #ZipcodeList              
    CREATE TABLE #ZipcodeList(Zipcode varchar(50))              
              
    INSERT INTO #ZipcodeList(Zipcode)              
    SELECT DISTINCT Zipcode               
     FROM ZIPCodeMASter ZCM WITH (NOLOCK)                      
    INNER JOIN CityMaster CM WITH (NOLOCK)                      
     ON CM.CityID = ZCM.CityID                      
    INNER JOIN StateMaster SM WITH (NOLOCK)                      
     ON SM.StateID = CM.StateID                      
    WHERE ZCM.Longitude BETWEEN @LowLongitude AND @HighLongitude                      
        AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude               
        AND SM.CountryID = @CountryID              
              
              
              
    IF EXISTS(Select 1 from #ZipcodeList)              
    BEGIN              
        SET @CNT = @CNT + 1           
        INSERT INTO #BasicSearchRequirement (RequirementID, ID)                      
        SELECT DISTINCT                      
         RM.RequirementID, @CNT                     
        FROM RequirementMASter RM WITH (NOLOCK)                     
        INNER JOIN #BasicSearchRequirement RT                      
         ON RM.RequirementID = RT.RequirementID                      
        INNER JOIN RequirementLocation RL WITH (NOLOCK)                      
         ON RM.RequirementID = RL.RequirementID                      
        INNER JOIN AddressMASter AM WITH (NOLOCK)                      
         ON RL.AddressID = AM.AddressID                      
        INNER JOIN ZipcodeMaster ZCM WITH (NOLOCK)                      
         ON AM.ZIPCodeID = ZCM.ZIPCodeID                 
        WHERE RT.ID = (@CNT - 1)              
            AND EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = Zcm.Zipcode )    
   AND RM.CountryID = @CountryID    
              
       
     UNION ALL          
              
         SELECT DISTINCT RL.RequirementID, RM.CompanyID                               
         FROM TalentArbor.dbo.RequirementMaster RM WITH (NOLOCK)       
          INNER JOIN #BasicSearchRequirement RT                      
                    ON RM.RequirementID = RT.RequirementID       
          INNER JOIN TalentArbor.dbo.RequirementOtherLocation RL WITH (NOLOCK)        
                    ON RL.RequirementID = RM.RequirementID       
          INNER JOIN TalentArbor.dbo.RequirementStatusTxn RST WITH (NOLOCK)       
                    ON RL.RequirementID=RST.RequirementID       
          INNER JOIN TalentArbor.dbo.AddressMASter AM WITH (NOLOCK)       
                    ON RL.AddressID = AM.AddressID                                                           
          INNER JOIN TalentArbor.dbo.ZIPCodeMaster ZCM WITH (NOLOCK)       
                    ON AM.ZIPCodeID = ZCM.ZIPCodeID                                                               
               WHERE  RT.ID = (@CNT - 1)              
                    --AND ((@CompanyID = 1 AND RL.CompanyID = 1)       
                    -- OR (@CompanyID = 14 AND RL.CompanyID IN (1, 14)))     
                     AND RST.StatusID=1       
                 AND EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = Zcm.Zipcode )       
                 AND RM.CountryID = @CountryID    
      
            -------------- DE JobCollection Filter by Zipcode  -------------------                
           
       INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
       SELECT  jc.JobCollectionID ,  @JC_CNT        
       FROM dbo.JobCollection jc WITH (NOLOCK)          
       WHERE jc.JVID IS NOT NULL                
         AND jc.Location IS NOT NULL                  
         AND jc.IsActive = 1                    
         AND jc.JobStatus = 1            
         AND JC.JobCollectionSourceID = 2      
         AND EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = jc.Zipcode )          
                
       END                                    
  END                  
           
       DROP TABLE IF EXISTS #ZipcodeList;                      
      
       CREATE NONCLUSTERED INDEX [Ix_AllJobColls0000011EA53B]       
       ON [dbo].[#AllJobColls] ([JobCollectionID],[CNT])       
                                
  --==========================================================                                
  --By Jobtitle and Keywords                                
  --==========================================================                                
  IF @Keywords IS NOT NULL                       
   AND @Keywords <> '""'                      
   AND @Keywords <> ''                      
  BEGIN        
      
   SET @CNT = @CNT + 1;              
                  
     INSERT #BasicSearchRequirement (RequirementID, ID)                      
        SELECT DISTINCT                      
         RM.RequirementID, @CNT                      
        FROM RequirementMASter RM WITH (NOLOCK)                      
        INNER JOIN #BasicSearchRequirement RT                      
         ON RM.RequirementID = RT.RequirementID                      
        INNER JOIN JobTitleMASter JT WITH (NOLOCK)                      
       ON RM.JobTitleID = JT.JobTitleID                      
        WHERE CONTAINS(JT.JobTitleText, @Keywords) and RT.ID = (@CNT - 1)                  
                      
        --UNION                      
                      
        --SELECT DISTINCT                      
        -- RM.RequirementID, @CNT                      
        --FROM RequirementMASter RM WITH (NOLOCK)                      
        --INNER JOIN #BasicSearchRequirement RT                      
        -- ON RM.RequirementID = RT.RequirementID                      
        --WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)  and RT.ID = (@CNT - 1)                     
              
        UNION                      
                      
        SELECT DISTINCT                      
         RM.RequirementID, @CNT                        
        FROM RequirementMASter RM WITH (NOLOCK)                      
        INNER JOIN #BasicSearchRequirement RT                      
         ON RM.RequirementID = RT.RequirementID                      
        WHERE EXISTS (SELECT                      
          1                      
            FROM [dbo].[CandidateDesiredJobTitleTxn] CD WITH (NOLOCK)               
            INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON CD.JobTitleID = JT.JobTitleID                      
                WHERE CONTAINS(JT.JobTitleText, @Keywords)              
                    AND CD.JobTitleID = RM.JobTitleID)                
         AND RT.ID = (@CNT - 1)         
             
          SET @JC_CNT = @JC_CNT + 1;                
           -- select @Keywords    
    
         --SELECT JC.JobCollectionID , Jc.Jobtitle                 
         --  FROM JobCollection JC WITH (NOLOCK)       
         --       INNER JOIN #AllJobColls T ON T.JobCollectionID = JC.JobCollectionID  and t.CNT = @JC_CNT - 1      
         --WHERE  CONTAINS((JC.JobTitle), @Keywords)         
                  
           INSERT INTO #AllJobColls ( JobCollectionID, CNT )                
           SELECT JC.JobCollectionID , @JC_CNT                   
           FROM JobCollection JC WITH (NOLOCK)       
                INNER JOIN #AllJobColls T ON T.JobCollectionID = JC.JobCollectionID  and t.CNT = @JC_CNT - 1      
           WHERE  CONTAINS((JC.JobTitle), @Keywords)               
      
        END                      
        
        ----Select * from #AllJobColls    
        DROP TABLE IF EXISTS #FilteredJobColls;                  
        CREATE TABLE #FilteredJobColls (JobCollectionID INT, CreatedDate datetime );                 
           
    
        INSERT INTO #FilteredJobColls(JobCollectionID, CreatedDate)                
        SELECT   JC.JobCollectionID, JC.JobScrapedDate                
        FROM #AllJobColls T WITH(NOLOCK)                
                INNER JOIN JobCollection JC WITH (NOLOCK)                 
                        ON T.JobCollectionID = JC.JobCollectionID                
            Where T.CNT = @JC_CNT       
                AND NOT EXISTS(SELECT  1   from               
                             CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)                      
                         Where Onet1.CandidateID in (Select CandidateID from #CandidateList)                     
                          AND  Onet1.JobcollectionID = JC.JobCollectionID                   
                          AND Onet1.JobActivityTypeID =  @OnetID                      
                          AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL) )      
                  
            ORDER BY JC.JobScrapedDate               
              
             
        
         ;WITH Rlist AS (                 
                 SELECT ttt.RequirementID,       
                        ISNULL(RA.JobActivityDate, RM.CreatedDate) as CreatedDate,       
                        1 as SourceID,                
                        0 as IsOnet                      
                 FROM #BasicSearchRequirement   ttt                         
                    INNER JOIN RequirementMaster RM WITH (NOLOCK) on RM.RequirementID = ttt.RequirementID                         
                    OUTER APPLY(              
                        SELECT TOP 1 JobActivityDate from CandidateRequirementActivityTxn RA1 WITH (NOLOCK)                      
                        WHERE  RA1.CandidateID in (Select CandidateID from #CandidateList)                    
                        AND RA1.JobActivityTypeID IN (2, 4, 5)               
                        AND RA1.RequirementID = RM.RequirementID               
                        Order by CandidateRequirementActivityTxnID DESC              
                        ) RA                                          
                 WHERE ID = @CNT       
    
             UNION ALL                
                
                 Select JC.JobCollectionID as RequirementID , JC.CreatedDate, 2 as SourceID  ,              
                        0 IsOnet                      
                 FROM #FilteredJobColls JC               
                          
              UNION ALL              
                    Select RequirementID, CreatedDate, SourceID,   IsOnet                  
                    FROM #OnetJobsList    
                      
      
                )                
         INSERT INTO #FinalRequirementList(RequirementID, SourceID, TotalCount, IsOnet)                
         Select RequirementID, SourceID, Count(1) Over() TotalCount, IsOnet                  
  FROM Rlist ORDER BY IsOnet desc, CreatedDate DESC                  
            OFFSET @FirstRecord Rows                        
            FETCH NEXT @PageSize Rows ONLY                        
            OPTION (RECOMPILE);                   
              
            DROP TABLE IF EXISTS #AllJobColls;                      
            DROP TABLE IF EXISTS #FilteredJobColls;                
            DROP TABLE IF EXISTS #BasicSearchRequirement;                      
    
    
    
     
    
          IF (select Count(1) from #FinalRequirementList) <= 5 AND @MileCount <= 1    
          BEGIN    
            --select * from #FinalRequirementList    
            SET @Miles = CASE WHEN @MileCount = 0 THEN 30 END    
            -----------WHEN @MileCount = 1 THEN 50 END;    
            SET @MileCount = @MileCount + 1    
            --SELECT @Miles as Miles     
            Print 'Increase mile due to result set gets only less ot equal to 5 rows. (@Miles = 30)';    
            GOTO IncreaseMile;    
          END    
    
          OnetJobsOnly:    
    
------------------------------------------------- -------------------------------------------------                    
                      
    SELECT               
        CASE WHEN k.SourceID = 1 THEN JT.JobTitleText ELSE JC.JobTitle END  JobTitleText               
        ,CASE WHEN k.SourceID = 1 THEN ISNULL(JobDesc.Summary, RM.RequirementJobDescription)               
                ELSE (JC.JobDescription) END RequirementJobDescription                   
                       
       ,CASE                      
            WHEN RM.JobTypeID = 5 THEN 'Permanent'                      
            ELSE ISNULL(RM.RequirementDuration, '0')                      
            END AS RequirementDuration                      
       ,CAT.CategoryName                      
       ,JTM.JobTypeText                      
       ,OTM.DisplayCaption RemoteOptionType                         
       ,CASE WHEN k.SourceID = 1 THEN RM.RequirementID ELSE JC.JobCollectionID END  RequirementID                  
       ,DM.DepartmentName                      
       ,CASE WHEN k.SourceID = 1 THEN CM.ClientName   ELSE JC.Client END  ClientName                  
                    
       --,vw_Add.BaseAddress AS Location               
        ,[Location] =                 
        CASE WHEN k.SourceID = 1 THEN                 
            COALESCE(CMM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.zipcode, '')                 
          ELSE                  
            COALESCE(JC.CityName + ', ', '') + COALESCE(JC.StateShortName + ' ', '') + ISNULL(JC.zipcode, '') END              
              
       ,CASE WHEN k.SourceID = 1 THEN RM.CreatedDate  ELSE JC.CreatedDate END  CreatedDate                  
       ,S.SelectionDate AS AppliedDate                      
       ,CASE WHEN k.SourceID = 1 THEN CM.ClientID    ELSE JC.JobScrapingCompanyID END  ClientID                  
       ,CASE                      
          WHEN A.actionId IN (5) THEN 'Interview'                      
          WHEN A.actionId IN (8) THEN 'Not Selected'                      
          WHEN A.actionId IN (1, 2) THEN 'Applied'                 
          WHEN A.actionId IN (6, 7) THEN 'Hired'                      
          WHEN A.actionId IN (3, 4) THEN 'In Review'                      
          ELSE 'NA'                      
          END ApplicationStatus                      
        ,RA.JobActivityDate ViewDate                      
        ,COALESCE((SELECT TOP 1                      
            CandidateRequirementActivityTxnId                      
          FROM CandidateRequirementActivityTxn RA WITH (NOLOCK)                      
          WHERE RA.CandidateID in (Select CandidateID from #CandidateList)                     
          AND (RA.RequirementID = RM.RequirementID OR RA.JobcollectionID = JC.JobCollectionID)                        
          AND RA.JobActivityTypeID = 2)                      
         , 0) CandidateRequirementActivityTxnId                      
       ,TalentChannelID = Lnk.TalentChannelID                
              
       ,K.IsOnet                      
       ,COM.CountryShortName                      
       ,CASE WHEN k.SourceID = 1 THEN SM.StateShortName ELSE JC.StateShortName END as StateShortName                   
       ,CASE WHEN k.SourceID = 1 THEN CMM.CityName ELSE JC.CityName END as CityName                       
       ,k.TotalCount as TotalCount              
    FROM #FinalRequirementList K WITH (NOLOCK)                   
        LEFT JOIN RequirementMaster RM WITH (NOLOCK)  ON k.RequirementID = RM.RequirementID and K.SourceID = 1                   
        LEFT JOIN JobCollection JC  WITH (NOLOCK)  ON k.RequirementID = JC.JobCollectionID and K.SourceID = 2                    
        LEFT JOIN JobTitleMaster JT WITH (NOLOCK) ON JT.JobTitleID = RM.JobTitleID                      
        LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID AND S.CandidateID in (Select CandidateID from #CandidateList)                    
        LEFT JOIN SingleSelection ss WITH (NOLOCK) ON ss.SelectionID = S.SelectionID                      
        LEFT JOIN ActionMaster A WITH (NOLOCK) ON A.ActionID = ss.ActionID                      
        LEFT JOIN JobTypeMaster JTM WITH (NOLOCK) ON JTM.JobTypeID = RM.JobTypeID                      
        LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK) ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID                      
        LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID                      
        LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID                      
        LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID                      
        LEFT JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                      
        LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
        LEFT OUTER JOIN CityMaster CMM WITH (NOLOCK) ON ZCM.CityID = CMM.CityID                      
        LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CMM.StateID = SM.StateID                      
        LEFT OUTER JOIN CountryMaster COM WITH (NOLOCK) ON AM.CountryID = COM.CountryID                      
        LEFT JOIN CategoryMaster CAT WITH (NOLOCK) ON RM.CategoryID = CAT.CategoryID              
        LEFT JOIN LinkedServerMaster Lnk WITH (NOLOCK) ON Lnk.CompanyID = RM.CompanyID              
        OUTER APPLY(Select  Summary from AIDatalake.dbo.RequirementsMetaData RMD WITH (NOLOCK)                 
                WHERE RMD.RequirementID = RM.RequirementID                 
            )JobDesc                       
              
        OUTER APPLY(              
            SELECT TOP 1 JobActivityDate from CandidateRequirementActivityTxn RA1 WITH (NOLOCK)                      
            WHERE  RA1.CandidateID in (Select CandidateID from #CandidateList)                     
            AND RA1.JobActivityTypeID IN (2, 4, 5)               
            AND (RA1.RequirementID = RM.RequirementID OR RA1.JobcollectionID = JC.JobCollectionID)              
            Order by CandidateRequirementActivityTxnID DESC              
            ) RA               
                  
              
                     
  DROP TABLE IF EXISTS #FinalRequirementList;                      
                
 END TRY                      
 BEGIN CATCH                      
  EXEC uspErrorHandling;                      
 END CATCH;                      
END; 
GO
