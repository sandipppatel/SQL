                      
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_RequirementOrder_SASP]                      
 ----=============================================                      
 ----Author:  Suchit Khunt                      
 ----Create date: 31-03-2022                      
 ----Description: Get My Job Orders                      
 --Update History----===============================                      
 --Name : Aravindhan                      
 --Date : 22-June-2022                      
 --Desc : Included RequirementCode free text search     
  ------------------------------------------------------  
  --Name : Sunil Jadhav                      
 --Date : 04-July-2025                     
 --Desc : Added AND TSubmission.ActionID NOT IN (8, 9) to QualifiedSubmission section   
   ------------------------------------------------------  
  --Name : Aravindhan                     
 --Date : 04-July-2025                     
 --Desc : Added AND TSubmission.ActionID NOT IN 10 to QualifiedSubmission section   
/*                      
 EXEC Usp_SC_GetAll_RequirementOrder_SASP                  
  @PageNo= 1,                      
  @PageSize = 10,                        
  @OrderBy= 'Date',                      
  @SortBy = 'STATUS',                      
  @ClientID = 254,                      
  @StatusNames= null, --TBL: StatusMaster                      
  @DepartmentNames = NULL, --TBL: RequirementMaster                      
  @CityNames = NULL, --TBL: CityMaster                      
  @Skills = NULL, --TBL: RequirementSkill                      
  @CategoryNames = NULL, --TBL: RequirementMaster                      
  @FreeTextSearch= NULL,                      
  @MinLAI = 0,                      
  @MinJAI = 0,                      
  @Miles = 0,                      
  @ZipCode = NULL,                      
  @TalentChannelID = 0,                      
  @StateNames = NULL,                      
  @ZipcodeNames = NULL,                      
  @RemoteTypes = NULL                      
  ,@CountPanel =0                  
                      
    EXEC Usp_SC_GetAll_RequirementOrder_SASP                   
 @PageNo= 1,                      
  @PageSize = 750,                  
  @ClientID = 254,                           
  @TalentChannelID  = 2                      
                      
                      
                         
*/                      
                      
/* History =============================================                      
 Author   Date   Description                      
                   
*/                      
-- =============================================                       
                      
--DECLARE                       
@PageNo AS INT = 1,                      
@PageSize AS INT = 10,                        
@OrderBy AS VARCHAR(250) = NULL,                      
@SortBy AS VARCHAR(10) = NULL,                      
@ClientID AS INT = NULL, --TBL: RequirementMaster                      
@StatusNames AS VARCHAR(2000) = NULL, --TBL: StatusMaster                      
@DepartmentNames AS VARCHAR(2000) = NULL, --TBL: RequirementMaster                      
@CityNames AS VARCHAR(2000) = NULL, --TBL: CityMaster                      
@Skills AS VARCHAR(MAX) = NULL, --TBL: RequirementSkill                      
@CategoryNames AS VARCHAR(2000) = NULL, --TBL: RequirementMaster                      
@FreeTextSearch AS VARCHAR(2000) = NULL,                      
@MinLAI AS INT = 0,                      
@MinJAI AS INT = 0,                      
@Miles AS INT = 0,                      
@ZipCode AS VARCHAR(20) = NULL,                      
@TalentChannelID INT  = 0,                      
@StateNames AS VARCHAR(2000) = NULL,                      
@ZipcodeNames AS VARCHAR(2000) = NULL,                      
@RemoteTypes AS VARCHAR(2000) = NULL,                      
@CountPanel INT = 0                      
                  
AS                      
BEGIN                      
 BEGIN TRY                      
   SET NOCOUNT ON;                      
                      
     DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;                      
  DECLARE @Db varchar(50) = NULL                      
  IF @FreeTextSearch is null OR @FreeTextSearch = ''                      
BEGIN                      
    SET @FreeTextSearch  = '""'                      
   END                      
                       
                  
                      
                   
    DECLARE @CompanyID INT  = 0;                  
                   
                     
    --ADDED THIS CONDITION TO change into CompanyID                   
   --IF @TalentChannelID = 2                  
   -- SET @CompanyID = 14                  
   --ELSE IF @TalentChannelID = 3                  
   -- SET @CompanyID = 1;                   
            
             
                  
   SELECT @CompanyID = CompanyID From LinkedServerMaster WITH(NOLOCK) WHERE TalentChannelID = @TalentChannelID            
                  
    print @TalentChannelID                  
    print @CompanyID                  
                    
                      
-----------Select 'Start SA'                       
                      
  DECLARE @RequirementSearch TABLE (ID int , RequirementID INT)                      
  DECLARE @RequirementSearchIDs TABLE (ID int, RequirementID INT)                      
  DECLARE @FinalRequirementSearch TABLE (RequirementID INT, CNT INT)                      
  DECLARE @Cnt int = 1;                      
                      
---------------------- Client Wise Search ------------                      
  IF @ClientID IS NOT NULL AND @ClientID <> 0                      
  BEGIN                       
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT                       
     @Cnt, RM.RequirementID                      
    FROM RequirementMaster RM WITH (NOLOCK)                      
    LEFT JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID               WHERE RM.ClientID = @ClientID                       
  END;                      
--------------------------- END ----------------------                      
                      
---------------------- Status Wise Search ------------                      
  IF @StatusNames IS NOT NULL AND @StatusNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                          
    INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID                      
    INNER JOIN StatusMaster SM WITH(NOLOCK) ON SM.StatusId = RST.StatusID                      
     WHERE SM.StatusName IN (SELECT Data FROM dbo.Udf_SC_Split(@StatusNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch T                      
        WHERE T.RequirementID = rm.RequirementID                      
      )                                 
  END;                        
--------------------------- END ----------------------                      
                      
---------------------- Department Wise Search --------                      
  IF @DepartmentNames IS NOT NULL AND @DepartmentNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
     INNER JOIN DepartmentMaster DM  WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID                       
     WHERE DM.DepartmentName IN (SELECT data FROM dbo.Udf_SC_Split(@DepartmentNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t                      
        WHERE t.RequirementID = rm.RequirementID                      
      )                                 
  END;                      
--------------------------- END ----------------------                      
                      
---------------------- Remote Type Wise Search -------                      
  IF @RemoteTypes IS NOT NULL AND @RemoteTypes <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
     INNER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID                       
     WHERE ROTM.DisplayCaption IN (SELECT data FROM dbo.Udf_SC_Split(@RemoteTypes,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t                      
        WHERE t.RequirementID = rm.RequirementID                      
      )                                 
  END;                        
--------------------------- END ----------------------                      
                      
---------------------- City Wise Search --------------                      
  IF @CityNames IS NOT NULL AND @CityNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                      
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)                      
      ON RM.RequirementID = RL.RequirementID                      
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)                      
      ON RL.AddressID = AM.AddressID                      
     LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)                      
      ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)                      
      ON CM.CityID = ZCM.CityID                       
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)                      
      ON SM.StateID = CM.StateID                      
     WHERE CM.CityName IN (SELECT Data FROM dbo.Udf_SC_Split(@CityNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t1                      
        WHERE t1.RequirementID = rm.RequirementID                      
      )                                 
  END;                        
--------------------------- END ----------------------                      
                      
---------------------- State Wise Search --------------                      
  IF @StateNames IS NOT NULL AND @StateNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                      
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)                      
      ON RM.RequirementID = RL.RequirementID                      
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)                      
      ON RL.AddressID = AM.AddressID                      
     LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)                      
      ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)                      
      ON CM.CityID = ZCM.CityID                       
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)                      
      ON SM.StateID = CM.StateID                      
     WHERE SM.StateName IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t1                      
        WHERE t1.RequirementID = rm.RequirementID                      
      )                                 
  END;                        
--------------------------- END ----------------------                      
                      
---------------------- Zipcode Wise Search -----------                      
  IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                      
     LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)                      
      ON RM.RequirementID = RL.RequirementID                      
     LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)                      
      ON RL.AddressID = AM.AddressID                      
     LEFT OUTER JOIN ZIPCodeMaster ZCM WITH (NOLOCK)                      
      ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
     LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)               
      ON CM.CityID = ZCM.CityID                       
     LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)                      
      ON SM.StateID = CM.StateID                      
     WHERE ZCM.ZIPCode IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t1                      
        WHERE t1.RequirementID = rm.RequirementID                      
      )                          
  END;                        
--------------------------- END ----------------------                      
                      
---------------------- Skill Wise Search -------------                      
  IF @Skills IS NOT NULL AND @Skills <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)           
         
   SELECT  DISTINCT       
  @Cnt,  RM.RequirementID  AS RequirementCount      
 FROM DBO.RequirementMaster RM WITH (NOLOCK)              
 LEFT JOIN DBO.RequirementSkill RS WITH (NOLOCK)           
     ON RS.RequirementID = RM.RequirementID           
 CROSS APPLY STRING_SPLIT(RS.Skills, ',')        
 WHERE         
 EXISTS                      
       (                      
         SELECT 1                      
         FROM @RequirementSearch t2                      
         WHERE t2.RequirementID = rm.RequirementID                      
       )       
 AND  TRIM(value) IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))        
  END;         
        
       
      
      
--------------------------- END ----------------------                      
                      
-------------------  Search String -------------------------------------                      
                      
  IF @FreeTextSearch != '""'                       
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
   SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
    INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON RM.JobtitleId = JTM.JobTitleID                      
    Where Contains(JTM.JobTitleText , @FreeTextSearch)                      
    AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t2                      
        WHERE t2.RequirementID = rm.RequirementID                      
      )                        
    UNION                       
                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
    Where Contains(RM.RequirementJobDescription, @FreeTextSearch)                      
    AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t2                      
        WHERE t2.RequirementID = rm.RequirementID                      
      )                       
   UNION                      
                      
    SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
    Where Contains(RM.RequirementCode, @FreeTextSearch)                      
    AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t2                      
        WHERE t2.RequirementID = rm.RequirementID                      
      )                        
  END      
--------------END  -------------------------------------------                      
                      
                      
---------------------- Category Wise Search ----------                      
  IF @CategoryNames IS NOT NULL AND @CategoryNames <> ''                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
   SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
     INNER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID                      
     WHERE CTM.CategoryName IN (SELECT data FROM dbo.Udf_SC_Split(@CategoryNames,','))                      
     AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t3                      
        WHERE t3.RequirementID = rm.RequirementID                      
      )                                 
  END;                      
                                            
--------------------------- END ----------------------                      
                       
                      
---------------------- Radius Wise Search ------------                      
                      
  DECLARE @HighLatitude FLOAT;                      
  DECLARE @LowLatitude FLOAT;                      
  DECLARE @HighLongitude FLOAT;                      
  DECLARE @LowLongitude FLOAT;                      
  DECLARE @StartLatitude FLOAT;                      
  DECLARE @StartLongitude FLOAT;                      
  DECLARE @LatitudeRange FLOAT;                      
  DECLARE @LongitudeRange FLOAT;                      
                        
  SELECT                      
   @StartLatitude = Latitude,                      
      @StartLongitude = Longitude                 
  FROM Zipcodemaster WITH (NOLOCK)                      
  WHERE ZipCode = @ZipCode;                      
                        
  SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);                      
  SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;                      
  SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);                      
  SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;                      
  SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));                      
  SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;                      
                  
  IF @Miles IS NOT NULL AND @Miles <> 0 AND @ZipCode IS NOT NULL AND @ZipCode <> ''                       
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
   SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                          
    LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)                      
ON RM.RequirementID = RL.RequirementID                      
    LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)                      
     ON RL.AddressID = AM.AddressID                      
    LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)                      
     ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
    LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)                      
     ON CM.CityID = ZCM.CityID                      
    LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)                      
     ON SM.StateID = CM.StateID                      
    WHERE (ZCM.Longitude BETWEEN @LowLongitude AND @HighLongitude                      
    AND ZCM.Latitude BETWEEN @LowLatitude AND @HighLatitude)                      
    AND EXISTS                      
      (                      
        SELECT 1                      
        FROM @RequirementSearch t4                      
        WHERE t4.RequirementID = RM.RequirementID                      
   );                          
  END;                      
--------------------------- END ------------------------                      
                       
                       
                      
---------------------- Minimum JAI Wise Search ----------                      
  IF @MinJAI IS NOT NULL AND @MinJAI <> 0                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
   SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
     LEFT OUTER JOIN JobPostTxn RCT WITH (NOLOCK) ON RCT.RequirementID = RM.RequirementID AND RCT.TalentChannelID=@TalentChannelID                      
     LEFT OUTER JOIN ScannedViewJob SVJ WITH (NOLOCK) ON SVJ.JobcollectionID = RCT.JobcollectionID                      
     LEFT OUTER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = RCT.JobcollectionID                      
     LEFT OUTER JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID =RM.RequirementID         
    --WHERE JCS.PAI IS NOT NULL AND ROUND(JCS.PAI, 2)  >= @MinJAI           
 WHERE RI.AAI IS NOT NULL AND ROUND(RI.AAI, 2)  >= @MinJAI                    
    AND EXISTS                      
     (                      
       SELECT 1                      
       FROM @RequirementSearch t5                      
       WHERE t5.RequirementID = rm.RequirementID                      
     )                                 
  END;                         
--------------------------- END ----------------------                      
                      
 /*                      
 EXEC Usp_SC_GetAll_RequirementOrder                       
 @ClientID = 110,                       
 @TalentChannelID = '2',                      
 @MinLAI = 0                      
 */                      
                      
---------------------- Minimum LAI Wise Search ----------                      
  IF @MinLAI IS NOT NULL AND @MinLAI <> 0                      
  BEGIN                      
   SET @Cnt = @Cnt + 1                      
   INSERT INTO @RequirementSearch (ID, RequirementID)                      
   SELECT @Cnt, RM.RequirementID                       
    FROM RequirementMaster RM WITH (NOLOCK)                       
     LEFT OUTER JOIN JobPostTxn RCT WITH (NOLOCK) ON RCT.RequirementID = RM.RequirementID AND RCT.TalentChannelID=@TalentChannelID                      
     LEFT OUTER JOIN ScannedViewJob SVJ WITH (NOLOCK) ON SVJ.JobcollectionID = RCT.JobcollectionID                      
     LEFT OUTER JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = RCT.JobcollectionID                          
     LEFT OUTER JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID =RM.RequirementID         
    -- WHERE JCS.LAI IS NOT NULL AND ROUND(JCS.LAI, 2)  >= @MinLAI            
 WHERE RI.TAI IS NOT NULL AND ROUND(RI.TAI, 2)  >= @MinLAI        
    AND EXISTS                      
     (    
       SELECT 1                      
       FROM @RequirementSearch t5                      
       WHERE t5.RequirementID = rm.RequirementID                      
     )                                 
  END;                         
--------------------------- END ----------------------                      
                      
----------------------Search Based On Count Panel on Topbar----------                      
  IF @CountPanel>0                      
  BEGIN                      
   print 'cnt:'+ str(@cnt)                      
                         
   SET @Cnt = @Cnt + 1                      
   IF(@CountPanel=1)--All Open                      
    BEGIN                      
     INSERT INTO @RequirementSearch (ID, RequirementID)                      
     SELECT @Cnt, RM.RequirementID                       
      FROM @RequirementSearch RM                       
       INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)                       
        ON RST.RequirementID = RM.RequirementID                      
      WHERE RST.StatusID=1                            
    END         
   ELSE IF(@CountPanel=4)--All Closed                      
    BEGIN                      
     INSERT INTO @RequirementSearch (ID, RequirementID)                      
     SELECT @Cnt, RM.RequirementID                       
      FROM @RequirementSearch RM                       
       INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)                       
        ON RST.RequirementID = RM.RequirementID                      
      WHERE RST.StatusID=2                            
    END                      
   ELSE IF(@CountPanel=2)--All Offer Received                      
    BEGIN                      
     INSERT INTO @RequirementSearch (ID, RequirementID)                      
     SELECT @Cnt, RM.RequirementID                       
      FROM @RequirementSearch RM                        
      INNER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID                      
      INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                      
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken                      
      WHERE MS.ActionTaken=6                            
    END                      
   ELSE IF(@CountPanel=3)--All Offer Accepted                      
    BEGIN                      
     INSERT INTO @RequirementSearch (ID, RequirementID)                      
     SELECT @Cnt, RM.RequirementID                       
      FROM @RequirementSearch RM                        
      INNER JOIN Selection S WITH (NOLOCK) ON S.RequirementID = RM.RequirementID                      
      INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                      
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = SS.SelectionID AND ss.ActionID = Ms.ActionTaken                      
      WHERE  MS.ActionTaken=7                            
    END                      
                          
  END;                         
--------------------------- END ----------------------                      
                      
                      
                      
  ;WITH ReqIDs  AS                       
     (                      
      SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID) RN,                       
      tt.RequirementID                       
      FROM @RequirementSearch tt                      
     )                       
    INSERT INTO @FinalRequirementSearch(RequirementID, CNT)                      
    SELECT ttt.RequirementID,rn                      
    FROM ReqIDs  ttt                       
  WHERE rn = @cnt                       
                      
  DECLARE @TotalSA INT=0                      
  DECLARE @TotalSP INT=0                      
  DECLARE @Total INT=0                      
                      
  SELECT  @TotalSA =Count(0) FROM  @FinalRequirementSearch                      
                      
  SELECT  @TotalSP =Count(0) FROM  @FinalRequirementSearch                      
                        
                    
                      
  SELECT @Total =ISNULL(@TotalSA,0)+ISNULL(@TotalSP,0)                      
                      
  print 'total sa:'+str(@TotalSA)                      
  print 'total sp:'+str(@TotalSP)                      
  print 'total:'+str(@total)                      
                      
                      
  --;WITH JobOrder  as (                      
  SELECT                       
   Row_number()over(order by RM.RequirementID asc)+@TotalSP as RowNums,                      
   RM.RequirementID,                      
      --(SELECT RequirementCode_Display FROM UDF_SC_GetRangamJobReqNo(@ClientID)) RequirementCode,                      
    RM.RequirementCode,                      
   RM.RequirementJobDescription,                      
   JT.JobTitleText,                       
   RD.CreatedDate,                      
   ST.StatusName,                       
   RequirementAddress = COALESCE(CM.CityName+', ', '') + COALESCE(SM.StateName+' ', ''),                      
      EAIScore = JCS.EAI,                       
   --JAIScore = JCS.PAI,                       
   --LAIScore =JCS.LAI,                      
   JAIScore = RI.AAI,                      
   LAIScore = RI.TAI,                      
   QualifiedSubmissionsSA = ISNULL((SELECT COUNT(SelectionID)                      
         FROM vw_Submission TSubmission WITH (NOLOCK)                      
        WHERE CompanyID = 14 AND SubmissionStatus = 2 AND  TSubmission.RequirementID = RM.RequirementID   
    AND TSubmission.ActionID NOT IN (8, 9,10)), 0),                       
    PotentialMatchesSA = ISNULL((SELECT COUNT(CD.CandidateID)                       
         FROM ResumeMatch RSM WITH (NOLOCK)                      
         INNER JOIN CandidateMaster CD WITH (NOLOCK) ON RSM.CandidateID =CD.CandidateID                      
        WHERE RM.CompanyID = 14 AND RSM.RequirementID = RM.RequirementID                     
        GROUP BY RSM.RequirementID),0),                  
  QualifiedSubmissionsSP = ISNULL((SELECT COUNT(SelectionID)                  
         FROM vw_Submission TSubmission WITH (NOLOCK)                  
        WHERE CompanyID = 1 AND SubmissionStatus = 2 AND TSubmission.RequirementID = RM.RequirementID  
   AND TSubmission.ActionID NOT IN (8, 9,10)),0 ),                   
    PotentialMatchesSP = ISNULL((SELECT COUNT(CD.CandidateID)                   
         FROM ResumeMatch RSM WITH (NOLOCK)                  
         INNER JOIN CandidateMaster CD WITH (NOLOCK) ON RSM.CandidateID =CD.CandidateID                  
        WHERE RM.CompanyID = 1 AND RSM.RequirementID = RM.RequirementID                  
        GROUP BY RSM.RequirementID), 0),                   
   --   QualifiedSubmissionsSP = 0,                      
   --PotentialMatchesSP = 0,                      
  -- Count(*) AS TotalCount,                      
               
    CASE             
        WHEN RM.CompanyID = 14 THEN 'SourceAbled'            
        WHEN RM.CompanyID = 1 THEN 'SourcePros'            
                    
    END AS TalentChannelText,            
                   
 --TalentChannelText = (Select DatabaseDisplayName FROM TalentChannel WITH(NOLOCK)  WHERE TalentChannelID = @TalentChannelID)            
   DM.DepartmentName, CATM.CategoryName                      
   ,JobCollectionID = ISNULL(ScanView.JobCollectionID, 0)                 
   ,ScannedViewJobID = ISNULL(ScanView.ScannedViewJobID, 0)                    
  --,@TalentChannelID as TalentChannelID            
  , CASE             
        WHEN RM.CompanyID = 14 THEN 2            
        WHEN RM.CompanyID = 1 THEN 3            
                    
    END AS TalentChannelID          
  ,TotalCount = COUNT(*) OVER()                  
  FROM                      
   @FinalRequirementSearch RS                       
   INNER JOIN RequirementMaster RM WITH(NOLOCK)                   
  ON RS.RequirementID = RM.RequirementID                   
    AND (                  
     (@TalentChannelID = 0 AND RM.CompanyID IN (1, 14))                   
     OR (@TalentChannelID <> 0 AND RM.CompanyID = @CompanyID)                  
    )-- Changes made to include companyID                   
   LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID                      
   LEFT OUTER JOIN JobTypeMaster JTM WITH (NOLOCK) ON RM.JobTypeID = JTM.JobTypeID                      
   LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID                      
   LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID                      
   LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID                       
   LEFT OUTER JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID                      
   LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID                       
   LEFT OUTER JOIN AddressMaSter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                      
   LEFT OUTER JOIN ZIPCodeMaSter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                      
   LEFT OUTER JOIN CityMaSter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID                      
   LEFT OUTER JOIN StateMaSter SM WITH (NOLOCK) ON CM.StateID = SM.StateID                      
   LEFT OUTER JOIN CategoryMaster CATM WITH (NOLOCK) ON CATM.CategoryID = RM.CategoryID                      
                            
   LEFT OUTER JOIN (                      
    SELECT RCT.RequirementID,MAX(ScannedViewJobID) AS ScannedViewJobID,RCT.JobcollectionID                      
    FROM JobPostTxn RCT WITH (NOLOCK)                       
    LEFT JOIN ScannedViewJob SVJ WITH (NOLOCK)                      
     ON SVJ.JobCollectionID = RCT.JobCollectionID                       
    INNER JOIN @FinalRequirementSearch FRS ON FRS.RequirementID=RCT.RequirementID                      
    WHERE RCT.TalentChannelID = @TalentChannelID                               
    GROUP BY RCT.RequirementID,RCT.JobcollectionID                      
   ) ScanView ON ScanView.RequirementID = RM.RequirementID                          
   LEFT JOIN JobCollectionScore JCS WITH (NOLOCK) ON JCS.JobCollectionID = ScanView.JobcollectionID                      
   LEFT OUTER JOIN RequirementIndicator RI WITH (NOLOCK) ON RI.RequirementID =RM.RequirementID                      
   ORDER BY --RowNum ,/*, , Skill*/                      
                    
   CASE                      
                WHEN @OrderBy = 'Date'                      
                     AND (@SortBy = 'DESC')                      
                THEN RD.CreatedDate          
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'Date'                      
                     AND (@SortBy = 'ASC')                      
                THEN RD.CreatedDate                      
            END ASC,                      
   CASE                   
                WHEN @OrderBy = 'Status'                      
                     AND (@SortBy = 'DESC')                      
                THEN ST.StatusName                      
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'Status'                      
                     AND (@SortBy = 'ASC')                      
                THEN ST.StatusName                      
            END ASC,                      
   CASE                      
                WHEN @OrderBy = 'Location'                      
                     AND (@SortBy = 'DESC')                      
                THEN COALESCE(CM.CityName+', ', '') + COALESCE(SM.StateName+' ', '')                     
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'Location'                      
                     AND (@SortBy = 'ASC')                      
                THEN COALESCE(CM.CityName+', ', '') + COALESCE(SM.StateName+' ', '')                     
            END ASC,                      
   CASE                      
                WHEN @OrderBy = 'Department'                      
                     AND (@SortBy = 'DESC')                      
                THEN DepartmentName                      
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'Department'                      
                     AND (@SortBy = 'ASC')                      
                THEN DepartmentName                      
            END ASC,                      
   CASE                      
                WHEN @OrderBy = 'Category'                      
                     AND (@SortBy = 'DESC')                      
                THEN CategoryName                      
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'Category'                      
                     AND (@SortBy = 'ASC')                      
                THEN CategoryName                      
            END ASC,                      
   CASE                      
                WHEN @OrderBy = 'MinJAI'                      
                     AND (@SortBy = 'DESC')                      
                THEN RI.AAI                      
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'MinJAI'                      
                     AND (@SortBy = 'ASC')                      
                THEN RI.AAI                          END ASC,                      
   CASE                      
                WHEN @OrderBy = 'MinLAI'                      
                     AND (@SortBy = 'DESC')                      
                THEN RI.TAI                      
            END DESC,                      
   CASE                      
                WHEN @OrderBy = 'MinLAI'                      
                     AND (@SortBy = 'ASC')                      
                THEN RI.TAI                      
            END ASC                      
  OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY                      
        OPTION(RECOMPILE);                      
                      
                       
   SET NOCOUNT OFF;                      
 END TRY                      
 BEGIN CATCH                      
  EXEC uspErrorHandling;                      
    END CATCH;                      
END

GO

