      
CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAll_Requirement]            
/*                
 Author   : Haresh                 
 Created date : 23 NOV 2023                
 Description  : List Of open requirement to display in TalentArbor job seeker search requirement                
 Parameters  : EXEC  [dbo].[Usp_SC_LinkedServer_GetAll_Requirement]                
     @Keywords = null,                
     @CityIDs = null,                
     @StateIDs = '',                
     @CountryID = 0,                
     @ZipCodeIds = null,                
     @ZipCode = NULL,                
     @Miles = 0,                
     @CategoryID = NULL,                
     @RemoteOptionTypeID=null,                
     @JobTypes = NULL,                
     @CandidateID =0,                    
     @CompanyID =1 ,          
     @RegionName = 'emea'          
              
--Update History              
-------------------------------------------------------------------------------              
--Sr.No      Updated date    Updated By   Description               
-- 1.        01 Jan 2024    Toseef    Corrected SavedJob logic and @ShareURL              
-- 2.        02 Jan 2024    Toseef    Save @Keywords Search History              
-- 3.        17 Jul 2025    Sandip    First Sorting with Jobtitle then others          
-- 4.        31 Oct 2025    Ravisha    Added condition when @RegionName does not have value       
          emea and has value equal to clientname then get that client id and show that client's data      
DECLARE          
 */          
@Keywords NVARCHAR(500) = '""',            
@CityIDs VARCHAR(2000) = NULL,            
@StateIDs VARCHAR(2000) = NULL,            
@CountryName VARCHAR(150) = NULL,            
@ZipCodeIds AS NVARCHAR(2000) = NULL,            
@ZipCode CHAR(11) = NULL,            
@Miles INT = 0,            
@CategoryID VARCHAR(200) = 0,            
@RemoteOptionTypeID VARCHAR(200) = NULL,            
@JobTypes VARCHAR(25) = NULL,            
@CandidateID INT = 0,            
@CompanyID INT = 14,            
@ClientID INT = 0,          
@RegionName VARCHAR(50) = NULL            
AS            
BEGIN            
 BEGIN TRY            
  SET NOCOUNT ON;            
            
  DECLARE @FirstRec INT            
      ,@SCNT INT = 1            
      ,@IsZipCode INT = 0            
      ,@SaveKeyword VARCHAR(500) = ''            
      ,@IsFilter BIT = 0            
      ,@RegionClientID INT = NULL;      
  SET @SaveKeyword = @Keywords;            
            
  IF @Keywords IS NULL            
  BEGIN            
   SET @Keywords = '""';            
  END;            
  IF @Keywords != '""'            
  BEGIN            
   SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);            
  END;            
            
  IF @ZipCodeIds IS NULL            
   OR @ZipCodeIds = '0'            
   OR @ZipCodeIds = ''            
  BEGIN            
   SET @ZipCodeIds = NULL;            
  END            
  ELSE            
  BEGIN            
   SET @IsFilter = 1;            
  END;            
            
  IF @CityIDs IS NULL            
   OR @CityIDs = '0'            
   OR @CityIDs = ''            
  BEGIN            
   SET @CityIDs = NULL;            
  END            
  ELSE            
  BEGIN            
   SET @IsFilter = 1;            
  END;            
            
  IF @StateIDs IS NULL            
   OR @StateIDs = '0'            
   OR @StateIDs = ''            
  BEGIN            
   SET @StateIDs = NULL;            
  END            
  ELSE            
  BEGIN            
   SET @IsFilter = 1;            
  END;            
  IF @RemoteOptionTypeID = ''            
  BEGIN            
   SET @RemoteOptionTypeID = NULL            
  END            
            
  IF @ZipCode = '0'            
   OR @ZipCode = ''            
  BEGIN            
   SET @ZipCode = NULL;            
  END;            
  IF @CategoryID = '0'            
   OR @CategoryID = ''            
  BEGIN            
   SET @CategoryID = NULL;            
  END            
  IF @RegionName is null          
  BEGIN          
    SET @RegionName = ''           
  END          
          
  DECLARE @HighLatitude FLOAT;            
  DECLARE @LowLatitude FLOAT;            
  DECLARE @HighLongitude FLOAT;            
  DECLARE @LowLongitude FLOAT;            
  DECLARE @StartLatitude FLOAT;            
  DECLARE @StartLongitude FLOAT;            
  DECLARE @LatitudeRange FLOAT;            
  DECLARE @LongitudeRange FLOAT;            
            
  CREATE TABLE #BasicSearchRequirement (            
   RequirementID INT       
  );            
  CREATE TABLE #BasicKeywordsRequirement (            
   RequirementID INT , SortID INT             
  );            
  CREATE TABLE #BasicCountryRequirement (            
   RequirementID INT            
  );            
  CREATE TABLE #BasicRemoteRequirement (            
   RequirementID INT            
  );            
  CREATE TABLE #BasicCategoryRequirement (            
   RequirementID INT            
  );            
  CREATE TABLE #BasicRadiusRequirement (            
   RequirementID INT            
  );            
            
  declare @emea varchar(50);          
  Set @emea = (Select top 1 keyvalue FROM appconfig where keytext='KeyWord.EMEARegion')          
      
  IF (LOWER(@RegionName) != LOWER(@emea) )      
  BEGIN      
 IF EXISTS (SELECT 1 FROM ClientMaster WITH(NOLOCK) WHERE LOWER(ClientName) = LOWER(@RegionName) AND IsActive = 1)       
 BEGIN      
  SET @RegionClientID = (SELECT ClientID FROM ClientMaster WITH(NOLOCK) WHERE LOWER(ClientName) = LOWER(@RegionName) AND IsActive = 1)       
 END      
  END      
          
  --====== Default OPEN AND PIPELINE====================================================                
  INSERT INTO #BasicSearchRequirement            
   SELECT DISTINCT            
    RM.RequirementID            
   FROM RequirementMaster RM WITH (NOLOCK)            
   INNER JOIN ClientMaster CM WITH (NOLOCK)            
    ON CM.ClientID = RM.ClientID            
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)            
    ON RST.RequirementID = RM.RequirementID            
   WHERE RM.CompanyID=@CompanyID  AND IsDisplayOnRangamSite = 1        
   AND ( StatusID  = 1         
       OR (StatusID = 10 and        
            CAST(RM.CreatedDate as date) > DATEADD(month,-6, getdate())    )        
       ) ------ Open Status/Pipeline          
           
   AND (@ClientID > 0 AND CM.ClientID = @ClientID  OR (@ClientID = 0  AND 1 = 1))          
   AND (          
    LOWER(@RegionName) != LOWER(@emea) -- allow all for non-EMEA          
    OR (          
        LOWER(@RegionName) = LOWER(@emea)          
        AND RM.CountryID NOT IN (1, 2, 6, 4, 33, 34, 35)          
    )          
    )        
   --- Below Code commented by sandip patel      
 AND (          
  (@RegionClientID IS NULL AND 1 = 1   )       
    OR (          
        @RegionClientID IS NOT NULL       
        AND CM.ClientID = @RegionClientID      
    )          
    )          
          
             
  ---- Select * from #BasicSearchRequirement          
            
  --==========================================================                
  --by Category                
  --==========================================================                
  IF @CategoryID IS NOT NULL            
  BEGIN            
   INSERT INTO #BasicCategoryRequirement            
    SELECT            
     RM.RequirementID            
    FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp            
     ON tmp.RequirementID = RM.RequirementID            
    INNER JOIN Categorymaster cat WITH (NOLOCK)            
     ON cat.CategoryID = RM.CategoryID            
    WHERE CategoryName IN (SELECT            
      data            
     FROM dbo.Udf_SC_Split(@CategoryID, ','));            
  END            
  ELSE            
  BEGIN            
   INSERT INTO #BasicCategoryRequirement            
    SELECT            
     RequirementID            
    FROM #BasicSearchRequirement            
  END          
  --==========================================================                
  --Remote Option type                
  --==========================================================                
            
  IF @RemoteOptionTypeID IS NOT NULL            
  BEGIN            
   INSERT INTO #BasicRemoteRequirement            
    SELECT            
     RM.RequirementID            
    FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp            
     ON tmp.RequirementID = RM.RequirementID            
    LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)            
     ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID            
    WHERE ISNULL(ROTM.DisplayCaption, 'Others') IN (SELECT            
      data            
     FROM dbo.Udf_SC_Split(@RemoteOptionTypeID, ','))            
            
  END            
  ELSE            
  BEGIN            
   INSERT INTO #BasicRemoteRequirement          
    SELECT            
     RequirementID            
    FROM #BasicSearchRequirement            
  END            
  --==========================================================                
  --By Location                
  --==========================================================                
            
  IF (@CountryName IS NOT NULL)            
  BEGIN            
   IF @StateIDs IS NULL            
    AND @CityIDs IS NULL            
    AND @ZipCodeIds IS NULL            
   BEGIN            
    INSERT INTO #BasicCountryRequirement            
     SELECT            
      RM.RequirementID            
     FROM RequirementMaster RM WITH (NOLOCK)            
     INNER JOIN #BasicSearchRequirement tmp            
      ON tmp.RequirementID = RM.RequirementID            
     INNER JOIN RequirementLocation RL WITH (NOLOCK)            
      ON RM.RequirementID = RL.RequirementID            
     INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)            
      ON RL.AddressID = RLOC.AddressID            
     WHERE RLOC.CountryName = @CountryName            
   END            
   ELSE            
   BEGIN            
    INSERT INTO #BasicCountryRequirement            
     SELECT            
      RM.RequirementID            
     FROM RequirementMaster RM WITH (NOLOCK)            
     INNER JOIN #BasicSearchRequirement tmp            
      ON tmp.RequirementID = RM.RequirementID            
     INNER JOIN RequirementLocation RL WITH (NOLOCK)            
      ON RM.RequirementID = RL.RequirementID            
     INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)            
      ON RL.AddressID = RLOC.AddressID            
     INNER JOIN (SELECT            
       ZIPCodeID            
      FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
      WHERE ZCM.CountryName = @CountryName            
      AND ZCM.StateName IN (SELECT            
        data            
       FROM dbo.Udf_SC_Split(@StateIDs, '#'))            
      UNION            
      SELECT            
       ZIPCodeID            
      FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
      WHERE ZCM.CountryName = @CountryName            
      AND ZCM.CityName IN (SELECT            
   data            
       FROM dbo.Udf_SC_Split(@CityIDs, '#'))            
      UNION            
      SELECT            
       ZIPCodeID            
      FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
      WHERE ZCM.CountryName = @CountryName            
      AND ZCM.zipcode IN (SELECT            
        data            
       FROM dbo.Udf_SC_Split(@ZipCodeIds, '#'))) x            
      ON x.ZIPCodeID = RLOC.ZIPCodeID            
            
            
   END            
  END            
  ELSE            
  IF @StateIDs IS NOT NULL            
   OR @CityIDs IS NOT NULL            
   OR @ZipCodeIds IS NOT NULL            
  BEGIN            
   INSERT INTO #BasicCountryRequirement            
    SELECT            
     RM.RequirementID            
    FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp            
     ON tmp.RequirementID = RM.RequirementID            
    INNER JOIN RequirementLocation RL WITH (NOLOCK)            
     ON RM.RequirementID = RL.RequirementID            
    INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)            
     ON RL.AddressID = RLOC.AddressID            
    INNER JOIN (SELECT            
      ZIPCodeID            
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
     WHERE ZCM.StateName IN (SELECT            
       data            
      FROM dbo.Udf_SC_Split(@StateIDs, '#'))            
     UNION            
     SELECT            
      ZIPCodeID            
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
     WHERE ZCM.CityName IN (SELECT            
       data            
      FROM dbo.Udf_SC_Split(@CityIDs, '#'))            
     UNION            
     SELECT            
      ZIPCodeID            
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK)            
     WHERE ZCM.CountryName = @CountryName            
     AND ZCM.zipcode IN (SELECT            
       data            
      FROM dbo.Udf_SC_Split(@ZipCodeIds, '#'))) x            
     ON x.ZIPCodeID = RLOC.ZIPCodeID            
            
  END            
  ELSE            
  BEGIN            
   INSERT INTO #BasicCountryRequirement            
    SELECT            
     RequirementID            
    FROM #BasicSearchRequirement            
  END            
  --==========================================================                
  --By Zipcode with given mile within a redius                
  --==========================================================                
  DECLARE @ZipcodeCnt INT            
  SELECT            
   @ZipcodeCnt = COUNT(0)            
  FROM dbo.Udf_SC_Split(@CityIDs, ',')            
  IF @ZipcodeCnt = -1            
  BEGIN            
   IF @Miles = 0            
    OR @Miles IS NULL            
   BEGIN            
    SET @Miles = 10;            
   END            
            
   DELETE FROM #BasicCountryRequirement            
   INSERT INTO #BasicCountryRequirement            
    SELECT            
     RequirementID            
    FROM #BasicSearchRequirement            
            
   DECLARE @ZipcodeID INT = 0            
   SELECT            
    @ZipcodeID = MIN(ZipcodeID)            
   FROM ZipcodeMaster WITH (NOLOCK)            
   WHERE CityID IN (SELECT            
     data            
    FROM dbo.Udf_SC_Split(@CityIDs, ','))            
   SELECT            
    @StartLatitude = Latitude            
      ,@StartLongitude = Longitude            
   FROM ZipcodeMaster WITH (NOLOCK)            
   WHERE ZipcodeID = @ZipcodeID;            
            
            
   SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);            
   SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;            
   SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);            
   SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;            
   SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));            
   SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;            
   SET @IsFilter = 1;            
            
   INSERT INTO #BasicRadiusRequirement            
    SELECT            
     RM.RequirementID            
    FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp            
     ON tmp.RequirementID = RM.RequirementID            
    INNER JOIN RequirementLocation RL WITH (NOLOCK)            
     ON RM.RequirementID = RL.RequirementID            
    INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)            
     ON RL.AddressID = RLOC.AddressID            
    WHERE RLOC.CountryName = @CountryName            
    AND (RLOC.Longitude BETWEEN @LowLongitude AND @HighLongitude            
    AND RLOC.Latitude BETWEEN @LowLatitude AND @HighLatitude)            
  END            
  ELSE            
  BEGIN            
   INSERT INTO #BasicRadiusRequirement            
    SELECT            
     RequirementID            
    FROM #BasicSearchRequirement            
  END            
  --==========================================================                
  --By Jobtitle and Keywords                
  --==========================================================                
  IF @Keywords IS NOT NULL            
   AND @Keywords <> '""'            
  BEGIN            
   --INSERT INTO #BasicKeywordsRequirement (RequirementID,SortID)           
   -- SELECT DISTINCT            
   --  RM.RequirementID, 1            
   -- FROM RequirementMaster RM WITH (NOLOCK)            
   -- INNER JOIN #BasicSearchRequirement tmp            
   --  ON tmp.RequirementID = RM.RequirementID            
   -- INNER JOIN JobTitleMASter JT WITH (NOLOCK)            
   --  ON RM.JobTitleID = JT.JobTitleID            
   -- WHERE CONTAINS(JT.JobTitleText, @Keywords)            
   --UNION            
   -- SELECT DISTINCT            
   --  RM.RequirementID, 0          
   -- FROM RequirementMaster RM WITH (NOLOCK)            
   -- INNER JOIN #BasicSearchRequirement tmp            
   --  ON tmp.RequirementID = RM.RequirementID            
   -- WHERE CONTAINS(RM.RequirementJobDescription, @Keywords)           
            
    SELECT              
     RM.RequirementID, @SCNT ID , 1 SortID        
     INTO #Keys        
    FROM RequirementMaster RM WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp            
     ON tmp.RequirementID = RM.RequirementID            
    INNER JOIN JobTitleMASter JT WITH (NOLOCK)            
     ON RM.JobTitleID = JT.JobTitleID            
    WHERE CONTAINS(JT.JobTitleText, @Keywords)            
              
     INSERT INTO #BasicKeywordsRequirement(RequirementID  ,  SortID)        
      Select RequirementID,   SortID        
      FROM #Keys        
              
            
     INSERT INTO #BasicKeywordsRequirement(RequirementID  ,  SortID)        
    SELECT         
     RM11.RequirementID,  0 SortID         
    FROM RequirementMaster RM11 WITH (NOLOCK)            
    INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM11.RequirementID            
    WHERE CONTAINS(RM11.RequirementJobDescription, @Keywords)          
        AND NOT EXISTS(Select 1 from #Keys Where #Keys.RequirementID = RM11.RequirementID)        
        
    DROP TABLE #Keys        
        
  END            
  ELSE            
  BEGIN            
   INSERT INTO #BasicKeywordsRequirement  (RequirementID,SortID)           
    SELECT            
     RequirementID, 0            
    FROM #BasicSearchRequirement            
  END            
            
            
  SELECT            
   RM.RequirementID            
     ,RM.RequirementCode            
     ,ISNULL(RM.RemoteOptionTypeID, 0) AS RemoteOptionTypeID            
     ,RemoteOptionTypeName = ROTM.DisplayCaption            
     ,JT.JobTitleText            
     ,RD.CreatedDate            
     ,RM.RequirementOpenDate            
     ,RequirementDuration =            
   CASE            
    WHEN RM.JobTypeID = 5 THEN 'Permanent'            
    ELSE ISNULL(RM.RequirementDuration, '0')            
   END            
     ,RM.RequirementCloseTentativeDate            
     ,RequirementJobDescriptionText =            
            SUBSTRING(REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', ''), 1, 310)            
            
     ,S.SelectionID            
     ,RequirementAddress = COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.zipcode, '')            
     ,StatusName =            
   CASE            
    WHEN ACM.ActionID IN (1, 2) THEN 'Applied'            
    WHEN ACM.ActionID = 3 THEN 'Submission'            
    WHEN ACM.ActionID = 4 THEN 'Shortlisted'            
    WHEN ACM.ActionID = 5 THEN 'Interview'            
    WHEN ACM.ActionID = 6 THEN 'Offer Received'            
    WHEN ACM.ActionID = 7 THEN 'Hired'            
    WHEN ACM.ActionID = 8 THEN 'Not Selected'            
    ELSE 'NA'            
   END            
     ,CTM.CategoryName            
     ,JobPostDuration =            
   CASE            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 12 THEN CONVERT(VARCHAR(20), RM.CreatedDate, 107)            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 8 THEN '8 Month ago'            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 6 THEN '6 Month ago'            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 4 THEN '4 Month ago'            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 2 THEN '2 Month ago'            
    WHEN DATEDIFF(MM, RM.CreatedDate, GETDATE()) > 1 THEN '1 Month ago'            
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 15 THEN '15 Days ago'            
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 7 THEN '7 Days ago'            
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) > 1 THEN '1 Days ago'            
    WHEN DATEDIFF(DD, RM.CreatedDate, GETDATE()) <= 1 THEN 'Today'            
   END            
     ,ShareUrl = (SELECT            
     URLName            
    FROM dbo.WebsiteURL WITH (NOLOCK)            
    WHERE URLID = 11)            
   + 'rid=' + LTRIM(STR(RM.RequirementID)) + '&tid=3&cid=' + LTRIM(STR(RM.ClientID))            
     ,RM.ClientID            
     ,TalentChannelID = LnkServer.TalentChannelID            
     ,CRTASaved.CandidateRequirementActivityTxnID            
     ,CRTA.JobActivityDate AS ViewDate            
     ,JType.JobTypeText            
     ,DM.DepartmentName            
     ,COM.CountryShortName            
     ,SM.StateShortName            
     ,CM.CityName            
  FROM #BasicKeywordsRequirement k           
  INNER JOIN #BasicCountryRequirement c  ON c.RequirementID = k.RequirementID            
  INNER JOIN #BasicRemoteRequirement rmt  ON rmt.RequirementID = k.RequirementID            
  INNER JOIN #BasicCategoryRequirement cat ON cat.RequirementID = k.RequirementID            
  INNER JOIN #BasicRadiusRequirement rad  ON rad.RequirementID = k.RequirementID            
  INNER JOIN RequirementMaster RM WITH (NOLOCK)  ON k.RequirementID = RM.RequirementID            
  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK)  ON RM.RequirementID = RL.RequirementID            
  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK)  ON RL.AddressID = AM.AddressID            
  LEFT OUTER JOIN ZipcodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID            
  LEFT OUTER JOIN CityMaster CM WITH (NOLOCK)  ON ZCM.CityID = CM.CityID            
  LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID            
  LEFT OUTER JOIN CountryMaster COM WITH (NOLOCK)  ON SM.CountryID = COM.CountryID            
  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK)  ON RM.JobTitleID = JT.JobTitleID            
  LEFT OUTER JOIN JobTypeMaster JType WITH (NOLOCK) ON JType.JobTypeID = RM.JobTypeID            
  LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID            
  LEFT OUTER JOIN Selection S WITH (NOLOCK)  ON S.RequirementID = RM.RequirementID  AND S.CandidateID = @CandidateID            
  LEFT OUTER JOIN SingleSelection SS WITH (NOLOCK)  ON SS.SelectionID = S.SelectionID            
  LEFT OUTER JOIN ActionMaster ACM WITH (NOLOCK)  ON ACM.ActionID = SS.ActionID            
  LEFT OUTER JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID            
  LEFT OUTER JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID            
  LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID            
  LEFT JOIN CandidateRequirementActivityTxn CRTA WITH (NOLOCK)  ON CRTA.RequirementID = RM.RequirementID            
                AND CRTA.JobActivityTypeID = 4            
                AND CRTA.CandidateID = @CandidateID            
  LEFT JOIN CandidateRequirementActivityTxn CRTASaved WITH (NOLOCK)  ON CRTASaved.RequirementID = RM.RequirementID            
                AND CRTASaved.JobActivityTypeID = 2            
                AND CRTASaved.CandidateID = @CandidateID            
  LEFT JOIN (          
        SELECT TOP 1 CompanyID,TalentChannelID FROM LinkedServerMaster LNK WITH(NOLOCK)           
        WHERE CompanyID=@CompanyID) LnkServer ON LnkServer.CompanyID=RM.CompanyID            
                      
ORDER BY k.SortID desc, ISNULL(RequirementOpenDate, RM.CreatedDate) DESC            
            
  DROP TABLE #BasicSearchRequirement;            
  DROP TABLE #BasicKeywordsRequirement            
  DROP TABLE #BasicCountryRequirement            
  DROP TABLE #BasicRemoteRequirement            
  DROP TABLE #BasicCategoryRequirement            
  DROP TABLE #BasicRadiusRequirement            
            
  -- Recent Search History Search              
  IF  @CandidateID IS NOT NULL            
   AND @CandidateID > 0            
  BEGIN            
   EXEC usp_RTN_IU_CandidateSearchHistory @CandidateID = @CandidateID            
              ,@SearchKeywords = @SaveKeyword            
              ,@Zipcode=@ZipCodeIds            
              ,@Miles=@Miles            
              ,@Cities=@CityIDs            
              ,@States=@StateIDs            
                       
  END            
            
 END TRY            
 BEGIN CATCH            
  EXEC dbo.uspErrorHandling;            
 END CATCH;            
END;

GO

