CREATE PROCEDURE [dbo].[USP_SC_Get_JobSeekerRecommenededJobList]                
/*                          
 =============================================================           
Author   : Vishakha thorave                          
Created date : 25th April 2022                          
Description  : Get candidate Profile                          
                        
SELECT * FROM candidatemaster where email='11@11.com'                        
Parameter  : EXEC [USP_SC_Get_JobSeekerRecommenededJobList] 1,10,2833112,0
----------------------------              
Changes History                          
Date  User  Description                          
14-11-22 Suchit  Total Count and Othre required fields Added                
08-06-2025 Sandip patel  Added IsOnet column to check if the job is ONET recommended or not.              
08-07-2025 Sandip Patel  Job Seeker Recommendations should be sorted by Job Activity date. CAB - 11932             
12-08-2025 Sunil Jadhav  added OPTION (MAXRECURSION 0); to avoid RECURSION 100 limt error 
08-02-2026 Sandip Patel  Add new temp table '#MainJobCollIDs' for reducing load of Jobcollection list    
DECLARE              
 ============================================= 
*/                
@PageNo INT = 1,                
@PageSize INT = 10,                
@CandidateID INT = 0,                    
@JobActivityTypeID INT = 0
AS                
BEGIN                
 BEGIN TRY                
                
                
  SET NOCOUNT ON;                
             
        
  DECLARE @OnetID INT, @CNT INT = 1, @CompanyID  int  = 0           
  SELECT                
   @OnetID = KeyValue                
  FROM Appconfig WITH(NOLOCK)               
  WHERE KeyText = 'JobType.Onet.Recommendation'                
                
  DECLARE @FirstRecord INT                
  SET @FirstRecord = (@PageNo - 1) * @PageSize;                
                
  DROP TABLE IF EXISTS #BasicSearchRequirement;        
  CREATE TABLE #BasicSearchRequirement (        
   RequirementID INT, ID INT );                
           
                
         
                
                
  DECLARE @Keywords VARCHAR(4000) = NULL                
      ,@CityID INT = NULL                
      ,@ZipCodeID INT = NULL                
      ,@Miles INT = 10 -- limites jobs under 10 miles because in 1000 mile lakh of job displays                
      ,@CountryID INT = 1                
                
           
  --- Select top 10 *  FROM [dbo].vw_SC_Candidate_Address WITH (NOLOCK)           
  --- Select top 10 * FROM [dbo].vw_CandidateSkills WITH (NOLOCK)         
          
SELECT  @ZipCodeID = ZIPCodeID             
        ,@CityID = CityID             
        ,@CountryID = CountryID 
        ,@CompanyID = CompanyID
  FROM [dbo].[Beta_vw_Candidate_Address] WITH (NOLOCK)                
  WHERE CandidateID = @CandidateID           
  OPTION (MAXRECURSION 0);          
            
  IF @ZipCodeID is null or @ZipCodeID = 0         
  BEGIN
    Select 'Zipcode is not existed.' as Msg;
    Return;        
  END        
           
  SELECT                
   @Keywords = '"' + LTRIM(REPLACE(REPLACE(CandidateSkills, '"', ''), ',', '" OR "')) + '"'                
  FROM [dbo].vw_CandidateSkills WITH (NOLOCK)                
  WHERE CandidateID = @CandidateID                
  Option (MAXRECURSION 0);          
                
  
  IF @Keywords IS null
  BEGIN
    Select 'Keywork is not existed.' as Msg;
    Return; 
  END
  IF @Keywords = ''
  BEGIN
    SET @Keywords = '""'
  END

  
    --SELECT @Keywords = STUFF( (Select distinct '" or "' + LTRIM(RTRIM(SkillName)) from AIdataLake.[dbo].[CandidateSkillsMetaData] SK WITH(NOLOCK)        
    --                INNER JOIN AIdataLake.[dbo].[CandidateInformationMetaData] CI WITH(NOLOCK)         
    --                    ON SK.CandidateInformationMetaDataID = CI.CandidateInformationMetaDataID        
    --            WHERE CI.CandidateID = @CandidateID and SK.SkillType in ('Technical Skills','UsedSkill') for XML PATH('')), 1,5,'')        
         
    --SET @Keywords = @Keywords + '"';        
        
 --Select @ZipCodeID, @CityID, @CountryID, @Keywords        
        
        
  IF @CityID IS NULL               
   OR @CityID =  0               
  BEGIN                
   SET @CityID = NULL                
  END                
  IF @ZipCodeID = 0               
   OR @ZipCodeID IS NULL                
  BEGIN                
   SET @ZipCodeID = NULL                
  END                
                
              
                
    
                
   INSERT INTO #BasicSearchRequirement(RequirementID, ID)                
   SELECT CTE.RequirementID, @CNT               
   FROM RequirementMaster RM WITH(NOLOCK)                
        INNER JOIN RequirementStatusTxn CTE WITH(NOLOCK) ON RM.RequirementID = CTE.RequirementID    
   WHERE StatusID = 1                
        AND NOT EXISTS(SELECT 1                
            FROM Selection S WITH (NOLOCK)                
            WHERE S.CandidateID = @CandidateID                
            AND S.RequirementID = CTE.RequirementID)                
                
    -----------------------------------------------------            
    -- Filter job collections            
    -----------------------------------------------------            
        
        DECLARE @JC_CNT INT  = 1          
                  
        DROP TABLE IF EXISTS #FilteredJobColls;            
        CREATE TABLE #FilteredJobColls (JobCollectionID INT, CreatedDate datetime );           
        
        DROP TABLE IF EXISTS #AllJobColls;            
        CREATE TABLE #AllJobColls (JobCollectionID INT PRIMARY KEY  );         
                
        INSERT INTO #AllJobColls (JobCollectionID )          
        SELECT DISTINCT JC.JobCollectionID             
            FROM vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK)               
        
        DROP TABLE IF EXISTS #MainJobCollIDs;            
        CREATE TABLE #MainJobCollIDs (JobCollectionID INT, CNT int );  
          
                
                
                
  IF (@ZipCodeID IS NOT NULL)                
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
       WHERE ZIPCodeID = @ZipCodeID  AND @CountryID = CountryID             
                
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
        
        
    --Select * from #ZipcodeList        
        
    --SELECT DISTINCT                
    --     RM.RequirementID           
    --    FROM RequirementMASter RM WITH (NOLOCK)                
  --    INNER JOIN #BasicSearchRequirement RT                
    --     ON RM.RequirementID = RT.RequirementID                
    --    INNER JOIN RequirementLocation RL WITH (NOLOCK)                
    --     ON RM.RequirementID = RL.RequirementID                
    --    INNER JOIN AddressMASter AM WITH (NOLOCK)                
    --     ON RL.AddressID = AM.AddressID                
    --    INNER JOIN ZipcodeMaster ZCM WITH (NOLOCK)                
    --     ON AM.ZIPCodeID = ZCM.ZIPCodeID           
    --    WHERE  EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = Zcm.Zipcode )        
        
        
        
        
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
                    AND ((@CompanyID = 1 AND RL.CompanyID = 1) 
                     OR (@CompanyID = 14 AND RL.CompanyID IN (1, 14))) AND RST.StatusID=1 
                 AND EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = Zcm.Zipcode ) 
               






            ---------- DE JobCollection Filter by Zipcode  -------------------          
            SET @JC_CNT = 1;          
            INSERT INTO #MainJobCollIDs ( JobCollectionID, CNT)          
            SELECT DISTINCT JC_State.JobCollectionID, @JC_CNT             
            FROM vw_JobCollectionWithLocationValueIndexed JC_State WITH (NOLOCK)
                INNER JOIN #AllJobColls T ON T.JobCollectionID = JC_State.JobCollectionID
                WHERE EXISTS(Select 1 from #ZipcodeList Zip WITH (NOLOCK) Where Zip.Zipcode = JC_State.Zipcode )        
                AND ((@Keywords = '""' and 1=1 ) OR ( @Keywords <> '""'                 
                          AND EXISTS(Select 1 from JobCollection JbC WITH (NOLOCK)              
                       WHERE CONTAINS((JbC.JobTitle, jbc.JobDescription), @Keywords) and Jbc.JobCollectionID = JC_State.JobCollectionID)          
                    ))
                
           
          
       END        
        
        
                
  END            
                  
  DROP TABLE IF EXISTS #ZipcodeList;                
                         
                
  --==========================================================                          
  --By Location                          
  --==========================================================                          
  --IF (@CityID IS NOT NULL)                
  --BEGIN             
          
        
        
        
  -- INSERT #BasicCityRequirement (RequirementID)                
  --  SELECT DISTINCT                
  --   RM.RequirementID                
  --  FROM RequirementMASter RM WITH (NOLOCK)                
  --  INNER JOIN #BasicSearchRequirement RT                
  --   ON RM.RequirementID = RT.RequirementID                
  --  INNER JOIN RequirementLocation RL WITH (NOLOCK)                
  --   ON RM.RequirementID = RL.RequirementID                
  --  INNER JOIN AddressMASter AM WITH (NOLOCK)                
  --   ON RL.AddressID = AM.AddressID                
  --  INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)                
  --   ON AM.ZIPCodeID = ZCM.ZIPCodeID                
  --  INNER JOIN CityMaster CM WITH (NOLOCK)                
  --   ON CM.CityID = ZCM.CityID                
  --  INNER JOIN StateMaster SM WITH (NOLOCK)                
  --   ON SM.StateID = CM.StateID                
  --  WHERE CM.CityID IN (SELECT                
  --    data                
  --   FROM dbo.Split(@CityIDs, ','))                
  --    OPTION (MAXRECURSION 0);            
              
                
  -- INSERT #BasicCityRequirement (RequirementID)                
  --  SELECT DISTINCT         
  --   RM.RequirementID                
  --  FROM RequirementMASter RM WITH (NOLOCK)                
  --  INNER JOIN #BasicSearchRequirement RT                
  --   ON RM.RequirementID = RT.RequirementID                
  --  INNER JOIN RequirementLocation RL WITH (NOLOCK)                
  --   ON RM.RequirementID = RL.RequirementID                
  --  INNER JOIN AddressMASter AM WITH (NOLOCK)                
  --   ON RL.AddressID = AM.AddressID                
  --  INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)                
  --   ON AM.ZIPCodeID = ZCM.ZIPCodeID                
  --  INNER JOIN CityMaster CM WITH (NOLOCK)                
  --   ON CM.CityID = ZCM.CityID                
  --  INNER JOIN StateMaster SM WITH (NOLOCK)                
  --   ON SM.StateID = CM.StateID                
  --  WHERE CM.CityID IN (SELECT                
  --    data                
  --   FROM dbo.Split(@CityIDs, ','))                
  --  AND EXISTS (SELECT                
  --    1                
  --   FROM [dbo].[CandidateRelocation] CR WITH (NOLOCK)                
  --   WHERE CR.CityID = CM.CityID                
  --   OR CR.StateID = SM.StateID)             
              
  --  OPTION (MAXRECURSION 0);            
          
  --END                
  --ELSE                
  --BEGIN                
  -- INSERT INTO #BasicCityRequirement (RequirementID)                
  --  SELECT                
  --   RequirementID                
  --  FROM #BasicSearchRequirement                
  --END                
                
  --==========================================================                          
  --==========================================================                          
  --By Jobtitle and Keywords                          
  --==========================================================                          
  IF @Keywords IS NOT NULL                 
   AND @Keywords <> '""'                
   AND @Keywords <> ''                
  BEGIN  
  
   -- Select 'Skill:' + @Keywords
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
                
        UNION                
                
        SELECT DISTINCT                
         RM.RequirementID, @CNT                
        FROM RequirementMASter RM WITH (NOLOCK)                
        INNER JOIN #BasicSearchRequirement RT                
         ON RM.RequirementID = RT.RequirementID                
        WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)  and RT.ID = (@CNT - 1)               
              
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
        
        
           ---- SET @JC_CNT = @JC_CNT + 1;          
           ---- INSERT INTO #MainJobCollIDs ( JobCollectionID, CNT )          
           ---- SELECT DISTINCT JC_Keyword.JobCollectionID , @JC_CNT             
           ----FROM vw_JobCollectionWithLocationValueIndexed JC_Keyword WITH (NOLOCK)           
           ----     WHERE EXISTS(Select 1 FROM #MainJobCollIDs T WHERE T.JobCollectionID = JC_Keyword.JobCollectionID AND CNT = @JC_CNT - 1)          
           ----     AND EXISTS(Select 1 from JobCollection JbC WITH (NOLOCK)              
           ----            WHERE CONTAINS((JbC.JobTitle, jbc.JobDescription), @Keywords) and Jbc.JobCollectionID = JC_Keyword.JobCollectionID)          
        
         
         

        END                
                
                
        
        INSERT INTO #FilteredJobColls(JobCollectionID, CreatedDate)          
        SELECT JC.JobCollectionID, JC.JobScrapedDate          
        FROM #MainJobCollIDs T WITH(NOLOCK)          
                INNER JOIN JobCollection JC WITH (NOLOCK)           
                        ON T.JobCollectionID = JC.JobCollectionID          
            Where T.CNT = @JC_CNT 
                AND NOT EXISTS(SELECT  1   from         
                             CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)                
                         Where Onet1.CandidateID = @CandidateID                
                          AND  Onet1.JobcollectionID = JC.JobCollectionID             
                          AND Onet1.JobActivityTypeID =  @OnetID                
                          AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL) )
            
            ORDER BY JC.JobScrapedDate         
        
        DROP TABLE IF EXISTS #MainJobCollIDs
        DROP TABLE IF EXISTS #AllJobColls

        CREATE TABLE #FinalRequirementList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, SourceID INT, TotalCount INT, IsOnet INT   )           
        
        
                  
     --Select * from #FilteredJobColls
        
        
        
         ;WITH Rlist AS (           
                 SELECT ttt.RequirementID, 
                        ISNULL(RA.JobActivityDate, RM.CreatedDate) as CreatedDate, 
                        1 as SourceID,         
                        ---CASE WHEN Onet.JobActivityTypeID = @OnetID THEN 1 ELSE 0 END  
                        0 as IsOnet                
                 FROM #BasicSearchRequirement   ttt                   
                    INNER JOIN RequirementMaster RM WITH (NOLOCK) on RM.RequirementID = ttt.RequirementID                   
                    OUTER APPLY(        
                        SELECT TOP 1 JobActivityDate from CandidateRequirementActivityTxn RA1 WITH (NOLOCK)                
                        WHERE  RA1.CandidateID = @CandidateID                
                        AND RA1.JobActivityTypeID IN (2, 4, 5)         
                        AND RA1.RequirementID = RM.RequirementID         
                        Order by CandidateRequirementActivityTxnID DESC        
                        ) RA        
                    --OUTER APPLY(SELECT TOP 1 JobActivityTypeID from         
                    --         CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)                
                    --     Where Onet1.CandidateID = @CandidateID                
                    --      AND Onet1.RequirementID = RM.RequirementID                                       
                    --      AND Onet1.JobActivityTypeID =  @OnetID                
                    --      AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)           
                    -- )Onet                                
                 WHERE ID = @CNT 
                    --AND NOT EXISTS(Select 1 from CandidateRequirementActivityTxn Onet1 WITH (NOLOCK) 
                    --               Where Onet1.CandidateID = @CandidateID                
                    --      AND Onet1.RequirementID = RM.RequirementID                                       
                    --      AND Onet1.JobActivityTypeID =  @OnetID                
                    --      AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)  )
          
                 UNION ALL          
          
                 Select JC.JobCollectionID as RequirementID , JC.CreatedDate, 2 as SourceID  ,        
                        --- CASE WHEN Onet.JobActivityTypeID = @OnetID THEN 1 ELSE 0 END 
                        0 IsOnet                
                 FROM #FilteredJobColls JC         
                     --OUTER APPLY(SELECT TOP 1 JobActivityTypeID from         
                     --        CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)                
                     --    Where Onet1.CandidateID = @CandidateID                
                     --     AND  Onet1.JobcollectionID = JC.JobCollectionID             
                     --     AND Onet1.JobActivityTypeID =  @OnetID                
                     --     AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)           
                     --)Onet
                     

                  UNION ALL   
                  SELECT Onet1.RequirementID, Onet1.JobActivityDate as CreatedDate , 1 as SourceID , 1 as  IsOnet 
                         FROM CandidateRequirementActivityTxn Onet1 WITH (NOLOCK) 
                            INNER JOIN RequirementStatusTxn CTE WITH(NOLOCK) ON Onet1.RequirementID = CTE.RequirementID    
                        WHERE StatusID = 1 
                            AND Onet1.CandidateID = @CandidateID                
                            AND Onet1.JobActivityTypeID =  @OnetID                
                            AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)
                            AND Onet1.RequirementID is not null and Onet1.JobcollectionID is null
                  UNION ALL   
                  SELECT Onet2.JobcollectionID RequirementID, Onet2.JobActivityDate as CreatedDate , 2 as SourceID , 1 as  IsOnet 
                         FROM CandidateRequirementActivityTxn Onet2 WITH (NOLOCK) 
                            INNER JOIN  vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK)    
                                    ON JC.JobCollectionID = Onet2.JobcollectionID
                         Where Onet2.CandidateID = @CandidateID                
                            AND Onet2.JobActivityTypeID =  @OnetID                
                            AND (Onet2.IsActive = 1 OR Onet2.IsActive IS NULL)
                            AND Onet2.RequirementID is  null and Onet2.JobcollectionID is not null

                )          
         INSERT INTO #FinalRequirementList(RequirementID, SourceID, TotalCount, IsOnet)          
         Select RequirementID, SourceID, Count(1) Over() TotalCount, IsOnet            
            FROM Rlist ORDER BY IsOnet desc, CreatedDate DESC            
            OFFSET @FirstRecord Rows                  
            FETCH NEXT @PageSize Rows ONLY                  
            OPTION (RECOMPILE);             
        
        
        
          
        
        
   -- Select * from #FinalRequirementList
        
               
                
  --INSERT INTO #BasicSearchRequirement (RequirementID)                
  -- SELECT                
  --  RequirementID                
  -- FROM CandidateRequirementActivityTxn T WITH (NOLOCK)                
  -- WHERE T.CandidateID = @CandidateID                
  -- AND T.JobActivityTypeID = @OnetID               
  -- AND (T.IsActive = 1 OR T.IsActive IS NULL)              
  -- AND NOT EXISTS (SELECT                
  --   1           
  --  FROM #BasicSearchRequirement bs WHERE  T.RequirementID = bs.RequirementID)                
                
  --INSERT INTO #BasicKeywordsRequirement (RequirementID)                
  -- SELECT                
  --  RequirementID                
  -- FROM CandidateRequirementActivityTxn T WITH (NOLOCK)                
  -- WHERE T.CandidateID = @CandidateID                
  -- AND T.JobActivityTypeID = @OnetID                
  -- AND (T.IsActive = 1 OR T.IsActive IS NULL)              
  -- AND NOT EXISTS(SELECT                
  --   1                
  --  FROM #BasicKeywordsRequirement bs1 WHERE  T.RequirementID = bs1.RequirementID)                
                
  --INSERT INTO #BasicCityRequirement (RequirementID)                
  -- SELECT                
  --  RequirementID                
  -- FROM CandidateRequirementActivityTxn T WITH (NOLOCK)                
  -- WHERE T.CandidateID = @CandidateID                
  -- AND T.JobActivityTypeID = @OnetID                
  -- AND (T.IsActive = 1 OR T.IsActive IS NULL)              
  -- AND NOT EXISTS(SELECT                
  --   1                
  --  FROM #BasicCityRequirement bs2 WHERE  T.RequirementID = bs2.RequirementID)               
                
  --INSERT INTO #BasicRadiusRequirement (RequirementID)                
  -- SELECT                
  --  RequirementID                
  -- FROM CandidateRequirementActivityTxn T WITH (NOLOCK)                
  -- WHERE T.CandidateID = @CandidateID                
  -- AND T.JobActivityTypeID = @OnetID                
  -- AND (T.IsActive = 1 OR T.IsActive IS NULL)              
  -- AND NOT EXISTS(SELECT                
  --   1          
  --  FROM #BasicRadiusRequirement bs3 WHERE  T.RequirementID = bs3.RequirementID)            
                
                
                
  --IF (@ZipCode IS NOT NULL                
  --OR @CityIDs IS NOT NULL                
  -- OR @Keywords IS NOT NULL)                
  --BEGIN                
                
   --==========================================================                          
   --Final Compare                          
   --==========================================================                          
   --INSERT INTO #BasicTemp (JobTitleText                
   --, RequirementJobDescription                
   --, RequirementDuration                
   --, CategoryName                
   --, JobTypeText                
   --, RemoteOptionType                
   --, RequirementID                
   --, DepartmentName                
   --, ClientName                
   --, Location                
   --, CreatedDate                
   --, AppliedDate                
   --, ClientID                
   --, ApplicationStatus                
   --, ViewDate                
   --, CandidateRequirementActivityTxnId                
   --, TalentChannelID, IsOnet, CountryShortName                
   --, StateShortName                
   --, CityName)                
                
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
        
       ,CASE WHEN k.SourceID = 1 THEN RM.CreatedDate  ELSE JC.JobScrapedDate END  CreatedDate            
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
          WHERE RA.CandidateID = @CandidateID                
          AND (RA.RequirementID = RM.RequirementID OR RA.JobcollectionID = JC.JobCollectionID)                  
          AND RA.JobActivityTypeID = 2)                
         , 0) CandidateRequirementActivityTxnId                
       ,TalentChannelID = Lnk.TalentChannelID          
       --,CASE                
        --WHEN Onet.JobActivityTypeID = @OnetID THEN 1                
        --    ELSE 0                 
        --    END         
       ,K.IsOnet                
       ,COM.CountryShortName                
       ,CASE WHEN k.SourceID = 1 THEN SM.StateShortName ELSE JC.StateShortName END as StateShortName             
       ,CASE WHEN k.SourceID = 1 THEN CMM.CityName ELSE JC.CityName END as CityName                 
       ,k.TotalCount as TotalCount        
    FROM #FinalRequirementList K WITH (NOLOCK)             
        LEFT JOIN RequirementMaster RM WITH (NOLOCK)  ON k.RequirementID = RM.RequirementID and K.SourceID = 1             
        LEFT JOIN JobCollection JC  WITH (NOLOCK)  ON k.RequirementID = JC.JobCollectionID and K.SourceID = 2              
        LEFT JOIN JobTitleMaster JT WITH (NOLOCK) ON JT.JobTitleID = RM.JobTitleID                
        LEFT JOIN Selection S WITH (NOLOCK) ON RM.RequirementID = S.RequirementID AND S.CandidateID = @CandidateID                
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
            WHERE  RA1.CandidateID = @CandidateID                
            AND RA1.JobActivityTypeID IN (2, 4, 5)         
            AND (RA1.RequirementID = RM.RequirementID OR RA1.JobcollectionID = JC.JobCollectionID)        
            Order by CandidateRequirementActivityTxnID DESC        
            ) RA         
        --OUTER APPLY(SELECT TOP 1 JobActivityTypeID from         
        --         CandidateRequirementActivityTxn Onet1 WITH (NOLOCK)                
        --     Where Onet1.CandidateID = @CandidateID                
        --      AND (Onet1.RequirementID = RM.RequirementID OR Onet1.JobcollectionID = JC.JobCollectionID)               
        --      AND Onet1.JobActivityTypeID =  @OnetID                
        --      AND (Onet1.IsActive = 1 OR Onet1.IsActive IS NULL)           
        -- )Onet        
        
               
  DROP TABLE #BasicSearchRequirement;                
  DROP TABLE #FinalRequirementList;                
  DROP TABLE #FilteredJobColls;          
          
 END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

