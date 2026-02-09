
CREATE PROCEDURE [dbo].[USP_AI_Get_JobList]                
/*                          
 =============================================================           
Author       : Sunil Jadhav                          
Created date : 13th Jan 2026                       
Description  : Get job list from candidate Profile                                                
Parameter    : EXEC [USP_AI_Get_JobList] @CandidateID=2922780                         
----------------------------              
Changes History                          
SR.no   Date            User          Description  
===============================================================  
*/ 
----DECLARE                
 @CandidateID  INT = 0
,@Keywords  VARCHAR(4000) = NULL                                              
AS                
BEGIN                
 BEGIN TRY                              
  SET NOCOUNT ON;                
                   
  DECLARE @OnetID INT, @CNT INT = 1, @CompanyID  int  = 0           
  SELECT                
   @OnetID = KeyValue                
  FROM Appconfig WITH(NOLOCK)               
  WHERE KeyText = 'JobType.Onet.Recommendation'                
            
  DROP TABLE IF EXISTS #BasicSearchRequirement;        
  CREATE TABLE #BasicSearchRequirement (        
   RequirementID INT, ID INT );                
         
        
  SELECT                
   @Keywords = '"' + LTRIM(REPLACE(REPLACE(CandidateSkills, '"', ''), ',', '" OR "')) + '"'                
  FROM [dbo].vw_CandidateSkills WITH (NOLOCK)                
  WHERE CandidateID = @CandidateID                
  Option (MAXRECURSION 0);          
                
  
  IF @Keywords IS null
  BEGIN
    Return; 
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
        CREATE TABLE #AllJobColls (JobCollectionID INT, CNT int );         
                
        INSERT INTO #AllJobColls ( JobCollectionID, CNT)          
        SELECT DISTINCT TOP 10000 JC.JobCollectionID , @JC_CNT             
            FROM vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK) ORDER BY JC.JobCollectionID
             
                
        
              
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
        
        
            SET @JC_CNT = @JC_CNT + 1;          
            INSERT INTO #AllJobColls ( JobCollectionID, CNT )          
            SELECT DISTINCT top 10000  JC_Keyword.JobCollectionID , @JC_CNT             
           FROM vw_JobCollectionWithLocationValueIndexed JC_Keyword WITH (NOLOCK)           
                WHERE
                EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_Keyword.JobCollectionID and t.CNT = @JC_CNT - 1)          
                    AND 
                EXISTS(Select 1 from JobCollection JbC WITH (NOLOCK)              
                       WHERE CONTAINS((JbC.JobTitle, jbc.JobDescription), @Keywords) and Jbc.JobCollectionID = JC_Keyword.JobCollectionID)          

        END                
                
       CREATE NONCLUSTERED INDEX [Ix_AllJobColls0000011EA53B] ON [dbo].[#AllJobColls] ([JobCollectionID],[CNT]) 
                
        
        INSERT INTO #FilteredJobColls(JobCollectionID, CreatedDate)          
        SELECT   JC.JobCollectionID, JC.JobScrapedDate          
        FROM #AllJobColls T WITH(NOLOCK)          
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
        
        CREATE TABLE #FinalRequirementList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, SourceID INT, TotalCount INT, IsOnet INT   )           
   
        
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
                 WHERE ID = @CNT 
          
                 UNION ALL          
          
                 Select JC.JobCollectionID as RequirementID , JC.CreatedDate, 2 as SourceID  ,        
                        --- CASE WHEN Onet.JobActivityTypeID = @OnetID THEN 1 ELSE 0 END 
                        0 IsOnet                
                 FROM #FilteredJobColls JC         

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
			
  CREATE TABLE #BasicTemp 
        (  
            RequirementID INT,
            JobTitleText NVARCHAR(MAX),
            Location NVARCHAR(1000),
			JobTypeText NVARCHAR(500),
			ClientName NVARCHAR(1000),
			CreatedDate DATETIME,
			PayRateToCandidate NUMERIC(9,2),
			SourceID INT,
			TotalCount INT 
        );       
		
INSERT INTO #BasicTemp (RequirementID,JobTitleText,Location,JobTypeText,ClientName,CreatedDate,PayRateToCandidate,SourceID,TotalCount)
    SELECT
        CASE WHEN k.SourceID = 1 THEN RM.RequirementID ELSE JC.JobCollectionID END AS RequirementID,
        CASE WHEN k.SourceID = 1 THEN JT.JobTitleText ELSE JC.JobTitle END AS JobTitleText,
        [Location] =
            CASE WHEN k.SourceID = 1 THEN
                COALESCE(CMM.CityName + ', ', '') +
                COALESCE(SM.StateShortName + ' ', '') +
                ISNULL(ZCM.ZipCode, '')
            ELSE
                COALESCE(JC.CityName + ', ', '') +
                COALESCE(JC.StateShortName + ' ', '') +
                ISNULL(JC.ZipCode, '')
            END
		,JTM.JobTypeText                
        ,CASE WHEN k.SourceID = 1 THEN CM.ClientName  ELSE JC.Client END  ClientName 
		,CASE WHEN k.SourceID = 1 THEN RM.CreatedDate  ELSE JC.JobScrapedDate END  CreatedDate
        ,CASE WHEN k.SourceID=1 THEN RPR.PayRateC2C ELSE NULL END AS PayRateToCandidate
		,k.SourceID
        , k.TotalCount
           

    FROM #FinalRequirementList K WITH (NOLOCK)
        LEFT JOIN RequirementMaster RM WITH (NOLOCK)
            ON k.RequirementID = RM.RequirementID AND K.SourceID = 1
		LEFT JOIN RequirementPayRateTXN RPR WITH (NOLOCK) 
		    ON k.RequirementID = RPR.RequirementID and K.SourceID = 1
        LEFT JOIN JobCollection JC WITH (NOLOCK)
            ON k.RequirementID = JC.JobCollectionID AND K.SourceID = 2
        LEFT JOIN JobTitleMaster JT WITH (NOLOCK)
            ON JT.JobTitleID = RM.JobTitleID
        LEFT JOIN Selection S WITH (NOLOCK)
            ON RM.RequirementID = S.RequirementID
           AND S.CandidateID = @CandidateID
        LEFT JOIN SingleSelection ss WITH (NOLOCK)
            ON ss.SelectionID = S.SelectionID
        LEFT JOIN ActionMaster A WITH (NOLOCK)
            ON A.ActionID = ss.ActionID
        LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)
            ON JTM.JobTypeID = RM.JobTypeID
        LEFT JOIN RemoteOptionTypeMaster OTM WITH (NOLOCK)
            ON OTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
        LEFT JOIN DepartmentMaster DM WITH (NOLOCK)
            ON DM.DepartmentID = RM.DepartmentID
        LEFT JOIN ClientMaster CM WITH (NOLOCK)
            ON CM.ClientID = RM.ClientID
        LEFT JOIN RequirementLocation RL WITH (NOLOCK)
            ON RL.RequirementID = RM.RequirementID
        LEFT JOIN AddressMaster AM WITH (NOLOCK)
            ON RL.AddressID = AM.AddressID
        LEFT JOIN ZIPCodeMaster ZCM WITH (NOLOCK)
            ON AM.ZIPCodeID = ZCM.ZIPCodeID
        LEFT JOIN CityMaster CMM WITH (NOLOCK)
            ON ZCM.CityID = CMM.CityID
        LEFT JOIN StateMaster SM WITH (NOLOCK)
            ON CMM.StateID = SM.StateID
        LEFT JOIN CountryMaster COM WITH (NOLOCK)
            ON AM.CountryID = COM.CountryID
        LEFT JOIN CategoryMaster CAT WITH (NOLOCK)
            ON RM.CategoryID = CAT.CategoryID
        LEFT JOIN LinkedServerMaster Lnk WITH (NOLOCK)
            ON Lnk.CompanyID = RM.CompanyID
        OUTER APPLY (
            SELECT Summary
            FROM AIDatalake.dbo.RequirementsMetaData RMD WITH (NOLOCK)
            WHERE RMD.RequirementID = RM.RequirementID
        ) JobDesc
        OUTER APPLY (
            SELECT TOP 1 JobActivityDate
            FROM CandidateRequirementActivityTxn RA1 WITH (NOLOCK)
            WHERE RA1.CandidateID = @CandidateID
              AND RA1.JobActivityTypeID IN (2, 4, 5)
              AND (RA1.RequirementID = RM.RequirementID
                   OR RA1.JobCollectionID = JC.JobCollectionID)
            ORDER BY CandidateRequirementActivityTxnID DESC
        ) RA

IF EXISTS (SELECT 1 FROM #BasicTemp)
BEGIN
    SELECT RequirementID,JobTitleText,Location,JobTypeText,ClientName,CreatedDate,PayRateToCandidate,SourceID,TotalCount FROM #BasicTemp;
END
ELSE
BEGIN
    SELECT
        NULL AS RequirementID,
        NULL AS JobTitleText,
        NULL AS Location,
		NULL AS JobTypeText,
		NULL AS ClientName,
		NULL AS CreatedDate,
		NULL AS PayRateToCandidate,
        NULL AS SourceID,
        NULL AS TotalCount;
END

  DROP TABLE IF EXISTS #BasicSearchRequirement;                
  DROP TABLE IF EXISTS #FinalRequirementList;                
  DROP TABLE IF EXISTS #AllJobColls;                
  DROP TABLE IF EXISTS #ZipcodeList;                
  DROP TABLE IF EXISTS #FilteredJobColls;  
  DROP TABLE IF EXISTS #BasicTemp;
          
 END TRY                
 BEGIN CATCH                
  EXEC uspErrorHandling;                
 END CATCH;                
END;

GO

