

CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAll_Requirement_V1]    
/*        
 Author         : Sandip PAtel                 
 Created date   : 05 Sep 2025         
 Based SP Name  : Usp_SC_LinkedServer_All_Requirement 
 Version        : V1
 Description    : List Of open requirement to display in TalentArbor job seeker search requirement        
 Parameters  : EXEC  [dbo].[Usp_SC_LinkedServer_GetAll_Requirement_V1]   
     @PageNo = 1,        
     @PageSize = 50,
     @Keywords = '""',        
     @CityIDs = '',        
     @StateIDs = '',        
     @CountryName = null,        
     @ZipCodeIds = null,        
     @ZipCode = NULL,        
     @Miles = 0,        
     @CategoryID = NULL,        
     @RemoteOptionTypeID=null,        
     @JobTypes = NULL,        
     @CandidateID =0,            
     @ClientID =  0 ,  
     @RegionName = null 
      
--Update History      
-------------------------------------------------------------------------------      
--Sr.No      Updated date    Updated By   Description       
1. Sandip Patel.  05 Sep 2025  Rewrite The Stored Proc for optimized purpose.


 */  
--DECLARE  
@PageNo                 NVARCHAR(3)     = 1,        
@PageSize               NVARCHAR(3)     = 50, 
@Keywords               NVARCHAR(500)   = '""', --------'"Associate Scientist"',    
@CityIDs                VARCHAR(2000)   = NULL,--'Akron, OH#Seattle, WA',---'Sanford, FL#Bothell, WA#Foster, RI', 
@StateIDs               VARCHAR(2000)   = NULL,--'Ohio (OH)#Washington (WA)', ---- 'Ohio (OH)#Washington (WA)',     
@CountryName            VARCHAR(150)    = NULL,--'United States', ---- 'United States',    
@ZipCodeIds             NVARCHAR(2000)  = NULL,--'Seattle, WA 98134#', ---'Foster City, CA 94404#Sanford, FL 32771#Andover, MA 01810',    
@ZipCode                CHAR(11)        = NULL,    
@Miles                  INT             = 25,    
@CategoryID             VARCHAR(200)    = NULL,--'Healthcare',    
@RemoteOptionTypeID     VARCHAR(200)    = NULL,--'On-site',    
@JobTypes               VARCHAR(25)     = NULL,    
@CandidateID            INT             = 0,    
@CompanyID              INT             = 0, ---    CompanyID = @CompanyID (Include SourcePros and SourceAbled)       
@ClientID               INT             = 0,  
@RegionName             VARCHAR(50)     = NULL    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  DECLARE @FirstRec INT, @PNo int  = 0, @PSize int  = 0
      ,@SCNT INT = 1    
      ,@IsZipCode INT = 0    
      ,@SaveKeyword VARCHAR(500) = ''    
      ,@IsFilter BIT = 0;    
 
  SET @PNo = CAST(@PageNo as INT);
  SET @PSize = CAST(@PageSize as INT);
  IF @PNo = 0        
  BEGIN        
   SET @PNo = 1;        
  END;        
        
  SELECT        
   @FirstRec = (@PNo - 1) * @PSize;

  ----------------- CompanyID = @CompanyID (Include SourcePros and SourceAbled) 
  --IF @CompanyID IS NOT NULL OR @CompanyID > 0 
  --BEGIN
  --  SET @CompanyID  = 0 
  --END

  SET @SaveKeyword = @Keywords;    
    
  IF @Keywords IS NULL    
  BEGIN    
        SET @Keywords = '""';    
  END;    
  IF @Keywords != '""'    
  BEGIN    
        SET @Keywords = dbo.Udf_SC_ProperStringforFullTextSearch(@Keywords);    
  END;    
    
  IF @ZipCodeIds IS NULL OR @ZipCodeIds = '0'  
  BEGIN    
   SET @ZipCodeIds = '';    
  END    
  ELSE    
  BEGIN    
   SET @IsFilter = 1;    
  END;    
    
  IF @CityIDs IS NULL OR @CityIDs = '0'     
  BEGIN    
   SET @CityIDs = '';    
  END    
  ELSE    
  BEGIN    
   SET @IsFilter = 1;    
  END;    
    
  IF @StateIDs IS NULL OR @StateIDs = '0'  
  BEGIN    
   SET @StateIDs = '';    
  END    
  ELSE    
  BEGIN    
   SET @IsFilter = 1;    
  END; 
  
  IF @RemoteOptionTypeID = ''    
  BEGIN    
   SET @RemoteOptionTypeID = NULL    
  END    
    
  --IF @ZipCode = '0' OR @ZipCode = ''    
  --BEGIN    
  -- SET @ZipCode = NULL;    
  --END;    
  IF @CategoryID = '0' OR @CategoryID = ''    
  BEGIN    
    SET @CategoryID = NULL;    
  END    
  IF @RegionName is null  
  BEGIN  
    SET @RegionName = ''   
  END  
   
  IF Object_ID('tempdb.dbo.#BasicSearchRequirement')IS NOT NULL
  BEGIN
        DROP TABLE #BasicSearchRequirement;
  END
  IF Object_ID('tempdb.dbo.#RequirementDefault')IS NOT NULL
  BEGIN
        DROP TABLE #RequirementDefault;
  END
  IF Object_ID('tempdb.dbo.#FinalRequirementList')IS NOT NULL
  BEGIN
        DROP TABLE #FinalRequirementList;
  END    

  CREATE TABLE #BasicSearchRequirement ( 
   RequirementID INT  
  );   
  CREATE TABLE #RequirementDefault ( 
   RequirementID INT, ID INT, SortID int default(0)    
  );  
  
    
  Declare @emea varchar(50);  
  Set @emea = (Select top 1 keyvalue FROM appconfig where keytext='KeyWord.EMEARegion')  
  
  --====== Default OPEN AND PIPELINE====================================================        
  INSERT INTO #BasicSearchRequirement(RequirementID  )   
   SELECT DISTINCT RM.RequirementID    
   FROM RequirementMaster RM WITH (NOLOCK)    
   INNER JOIN ClientMaster CM WITH (NOLOCK)    
    ON CM.ClientID = RM.ClientID    
   INNER JOIN RequirementStatusTxn RST WITH (NOLOCK)    
    ON RST.RequirementID = RM.RequirementID    
   WHERE IsDisplayOnRangamSite = 1
    AND 
   ( StatusID  = 1 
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
  
     
  INSERT INTO #RequirementDefault(RequirementID, ID  )  
  Select RequirementID, @SCNT  from #BasicSearchRequirement  
    
  --==========================================================        
  --by Category        
  --==========================================================        
  IF @CategoryID IS NOT NULL    
  BEGIN   
    SET @SCNT = @SCNT + 1

    --INSERT INTO #BasicCategoryRequirement
    INSERT INTO #RequirementDefault(RequirementID  , ID)
    SELECT RM.RequirementID, @SCNT     
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN #BasicSearchRequirement tmp    
     ON tmp.RequirementID = RM.RequirementID    
    INNER JOIN Categorymaster cat WITH (NOLOCK)    
     ON cat.CategoryID = RM.CategoryID    
    CROSS APPLY (SELECT value AS CategoryID
            FROM STRING_SPLIT(@CategoryID, ',')) ST
    WHERE  cat.CategoryName = ST.CategoryID 
     OPTION (maxrecursion 0);

  END    
  

  --==========================================================        
  --Remote Option type        
  --==========================================================        
    
  IF @RemoteOptionTypeID IS NOT NULL    
  BEGIN   
  ----SELECT '--Remote Option type  '
    SET @SCNT = @SCNT + 1
  --- INSERT INTO #BasicRemoteRequirement    
    INSERT INTO #RequirementDefault(RequirementID  , ID)
    SELECT RM.RequirementID, @SCNT
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN #BasicSearchRequirement tmp    
     ON tmp.RequirementID = RM.RequirementID    
    LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)    
     ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID
    CROSS APPLY (SELECT value AS RemoteOptionTypeID
            FROM STRING_SPLIT(@RemoteOptionTypeID, ',')) ST
    WHERE  ISNULL(ROTM.DisplayCaption, 'Others') = ST.RemoteOptionTypeID 
     OPTION (maxrecursion 0);
    
  END    
  
  


  --==========================================================        
  --By Location        
  --==========================================================        
    
  IF (@CountryName IS NOT NULL)    
  BEGIN 
  
   IF @StateIDs = ''    
    AND @CityIDs = ''
    AND @ZipCodeIds = ''
   BEGIN
    ----SELECT '--By Location 1 '

    SET @SCNT = @SCNT + 1
    ---INSERT INTO #BasicCountryRequirement   

    INSERT INTO #RequirementDefault(RequirementID  , ID)
     SELECT RM.RequirementID,   @SCNT  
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
    ----SELECT '--By Location 1 else '
   
    SET @SCNT = @SCNT + 1
    --INSERT INTO #BasicCountryRequirement  
     INSERT INTO #RequirementDefault(RequirementID  , ID)
     
     SELECT RM.RequirementID,   @SCNT      
     FROM RequirementMaster RM WITH (NOLOCK)    
     INNER JOIN #BasicSearchRequirement tmp    
      ON tmp.RequirementID = RM.RequirementID    
     INNER JOIN RequirementLocation RL WITH (NOLOCK)    
      ON RM.RequirementID = RL.RequirementID    
     INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)    
      ON RL.AddressID = RLOC.AddressID    
     INNER JOIN (    
       SELECT DISTINCT   
      ZIPCodeID    
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK) 
     CROSS APPLY (SELECT value AS StateIDs
            FROM STRING_SPLIT(@StateIDs, '#')) ST

     CROSS APPLY (SELECT value AS CityIDs
            FROM STRING_SPLIT(@CityIDs, '#')) CIT

     CROSS APPLY (SELECT value AS ZipCodeIds
            FROM STRING_SPLIT(@ZipCodeIds, '#')) Zip

     WHERE ZCM.CountryName = @CountryName 
        AND ((@StateIDs != '' AND  ZCM.StateName = ST.StateIDs) 
            OR 
            (@StateIDs  = '' AND  1 = 1))
        AND ((@CityIDs != '' AND  ZCM.CityName = CIT.CityIDs) 
            OR 
            (@CityIDs = '' AND  1 = 1))
        AND ((@ZipCodeIds != '' AND  ZCM.zipcode = Zip.ZipCodeIds) 
            OR 
            (@ZipCodeIds = '' AND  1 = 1)) 
       ) x    
      ON x.ZIPCodeID = RLOC.ZIPCodeID    
    OPTION (maxrecursion 0);
    
    
   END    
  END    
  ELSE    
  IF @StateIDs != ''   
   OR @CityIDs != ''  
   OR @ZipCodeIds != ''   
  BEGIN 
    ----SELECT '--By Location 2   '
  
   SET @SCNT = @SCNT + 1
    --INSERT INTO #BasicCountryRequirement  
    INSERT INTO #RequirementDefault(RequirementID  , ID)
     
    SELECT    
     RM.RequirementID, @SCNT    
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN #BasicSearchRequirement tmp    
     ON tmp.RequirementID = RM.RequirementID    
    INNER JOIN RequirementLocation RL WITH (NOLOCK)    
     ON RM.RequirementID = RL.RequirementID    
    INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK)    
     ON RL.AddressID = RLOC.AddressID    
    INNER JOIN (
    SELECT DISTINCT   
      ZIPCodeID    
     FROM vw_SC_LinkedServer_AddressDetail ZCM WITH (NOLOCK) 
     CROSS APPLY (SELECT value AS StateIDs
            FROM STRING_SPLIT(@StateIDs, '#')) ST

     CROSS APPLY (SELECT value AS CityIDs
            FROM STRING_SPLIT(@CityIDs, '#')) CIT

     CROSS APPLY (SELECT value AS ZipCodeIds
            FROM STRING_SPLIT(@ZipCodeIds, '#')) Zip

     WHERE ((@StateIDs != '' AND  ZCM.StateName = ST.StateIDs) 
            OR 
            (@StateIDs  = '' AND  1 = 1))
        AND ((@CityIDs != '' AND  ZCM.CityName = CIT.CityIDs) 
            OR 
            (@CityIDs = '' AND  1 = 1))
        AND ((@ZipCodeIds != '' AND  ZCM.zipcode = Zip.ZipCodeIds) 
            OR 
            (@ZipCodeIds = '' AND  1 = 1)) 
      
      ) x    
     ON x.ZIPCodeID = RLOC.ZIPCodeID    
     OPTION (maxrecursion 0);
    
  END 
   
        
   


  --==========================================================        
  --By Jobtitle and Keywords        
  --==========================================================        
  IF @Keywords IS NOT NULL    
   AND @Keywords <> '""'    
  BEGIN   
   ---- SELECT '--By Jobtitle and Keywords '
    SET @SCNT = @SCNT + 1;
    ; 
    with Keys as(
    SELECT      
     RM.RequirementID, @SCNT ID , 1 SortID   
    FROM RequirementMaster RM WITH (NOLOCK)    
    INNER JOIN #BasicSearchRequirement tmp    
     ON tmp.RequirementID = RM.RequirementID    
    INNER JOIN JobTitleMASter JT WITH (NOLOCK)    
     ON RM.JobTitleID = JT.JobTitleID    
    WHERE CONTAINS(JT.JobTitleText, @Keywords)    
      )
     INSERT INTO #RequirementDefault(RequirementID  , ID, SortID)
      Select RequirementID,   ID, SortID
      FROM Keys
      
      UNION 
    SELECT 
     RM11.RequirementID, @SCNT ID,  0 SortID 
    FROM RequirementMaster RM11 WITH (NOLOCK)    
    INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM11.RequirementID    
    WHERE CONTAINS(RM11.RequirementJobDescription, @Keywords)  
        AND NOT EXISTS(Select 1 from Keys Where Keys.RequirementID = RM11.RequirementID)


  END    
  

    --SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID  ) RN,         
    --      tt.RequirementID, ID, SortID , @SCNT         
    --      FROM #RequirementDefault tt    order by SortID desc
    --Select * from  #RequirementDefault tt where  ID =  2 order by SortID desc
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
--DECLARE  @TotalCount INT = 0 
  
-- SELECT @TotalCount = Count(Distinct RequirementID) FROM #RequirementDefault Where ID = @SCNT;
-- Select @TotalCount
----------------------------------------------------------------------------------------------------------
 
     CREATE TABLE #FinalRequirementList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, TotalCNT INT) 
     ;WITH RequirementIDs  AS         
     (        
          SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID  ) RN,         
          tt.RequirementID, ID, SortID          
          FROM #RequirementDefault tt         
     )            
     INSERT INTO #FinalRequirementList(RequirementID, TotalCNT)        
     SELECT ttt.RequirementID,         
          Count(1) OVER()        
     FROM RequirementIDs   ttt         
        INNER JOIN RequirementMaster RM WITH (NOLOCK) on RM.RequirementID = ttt.RequirementID         
        LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
     WHERE RN = @SCNT ------- AND CM.CompanyID = @CompanyID (Include SourcePros and SourceAbled)        
       ORDER BY  ttt.SortID DESC , ISNULL(RequirementOpenDate, RM.CreatedDate) DESC  
              
        OFFSET @FirstRec Rows        
        FETCH NEXT @PSize Rows ONLY        
        OPTION (RECOMPILE);   

--SElect * from #FinalRequirementList

    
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
     ,RequirementJobDescriptionText = JobDesc.Summary
         --   Convert(varchar(100), SUBSTRING(REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', ''), 1, 310) )   
    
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
     ,ShareUrl = (SELECT Top 1 URLName    
            FROM dbo.WebsiteURL WITH (NOLOCK) WHERE URLID = 11)    
   + 'rid=' + LTRIM(STR(RM.RequirementID)) + '&tid=3&cid=' + LTRIM(STR(RM.ClientID))    
     ,RM.ClientID    
     ,TalentChannelID = (  
        SELECT TOP 1 TalentChannelID FROM LinkedServerMaster LNK WITH(NOLOCK)   
        WHERE LNK.CompanyID=RM.CompanyID )  
     ,CRTASaved.CandidateRequirementActivityTxnID    
     ,CRTA.JobActivityDate AS ViewDate    
     ,JType.JobTypeText    
     ,DM.DepartmentName    
     ,COM.CountryShortName    
     ,SM.StateShortName    
     ,CM.CityName  
    -- ,k.SortID
    , k.TotalCNT as TotalCount 
  FROM #FinalRequirementList K   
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
  OUTER APPLY(Select  Summary from AIDatalake.dbo.RequirementsMetaData RMD WITH (NOLOCK) 
            WHERE RMD.RequirementID = RM.RequirementID 
        )JobDesc
           
  ORDER BY ID asc  
  


  DROP TABLE #RequirementDefault;    
  DROP TABLE #BasicSearchRequirement;    
  DROP TABLE #FinalRequirementList;
 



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

