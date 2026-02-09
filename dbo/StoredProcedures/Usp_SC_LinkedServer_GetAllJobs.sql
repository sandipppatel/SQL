

CREATE PROCEDURE [dbo].[Usp_SC_LinkedServer_GetAllJobs]          
/*              
 Author         : Sandip PAtel                       
 Created date   : 04 Nov 2025               
 Based SP Name  : Usp_SC_LinkedServer_GetAll_Jobs       
 Version        : V1      
 Description    : List Of open requirement and DE jobs to display in Rangamworks job seeker to search job/requirement              
 Parameters  : EXEC [Usp_SC_LinkedServer_GetAllJobs]        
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
     @RegionName = null,      
     @MinExp = NULL,      
     @MaxExp = NULL,      
     @Education = NULL       
            
--Update History            
-------------------------------------------------------------------------------            
--Sr.No   Updated date    Updated By         Description             
 1        08 Dec 2025     Sunil Jadhav       Added EducationText for Education filter which is based on HighestDegreeID of HighestDegreeMaster  
 2        09 Jan 2026     Sunil Jadhav       Added condtion in final selection to have only TLApproved Requirements of TA      
       
 */    
--DECLARE  
@PageNo                 INT     = 1,              
@PageSize               INT    = 10,       
@Keywords               NVARCHAR(500)   = NULL, --- '"Admin"',          
@CityIDs                VARCHAR(2000)   = NULL, --- 'New York, NY', --'POLAND, OH#Augusta, GA#Atlanta, GA',       
@StateIDs               VARCHAR(2000)   = NULL, --- 'Ohio (OH)#Washington (WA)#Georgia (GA)',           
@CountryName            VARCHAR(150)    = NULL, --- N'United States', --- 'Germany', ---- 'Germany', -- 'Ireland',          
@ZipCodeIds             NVARCHAR(2000)  = NULL, --- 'Foster City, CA 94404#Sanford, FL 32771#Andover, MA 01810',          
@ZipCode                CHAR(11)        = NULL,          
@Miles                  INT             = 0,          
@CategoryID             VARCHAR(200)    = NULL, ---'Healthcare',          
@RemoteOptionTypeID     VARCHAR(25)     = NULL,          
@JobTypes               VARCHAR(25)     = NULL,          
@CandidateID            INT             = 0,          
@CompanyID              INT             = 0,    ---(Include @CompanyID = 1 -> SourcePros and  @CompanyID = 14 ->  SourceAbled and  @CompanyID = 0 -> Combine jobs )             
@ClientID               INT             = 0,        
@RegionName             VARCHAR(50)     = NULL, --'emea',    
@ExperienceIDs          VARCHAR(50)     = NULL,      
@Education              VARCHAR(50)     = NULL--N'10,4' --  '"Bachelor Degree"'      
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON;          
          
  DECLARE @FirstRec INT, @PNo int  = 0, @PSize int  = 0      
      ,@SCNT INT = 1          
      ,@IsZipCode INT = 0          
      ,@SaveKeyword VARCHAR(500) = ''    
      ,@IsIncludeDEJobs int  = 0
      ,@CandidateLinkID Varchar(150) = null
  DECLARE @CandidateIDs TABLE (CandidateID int  )          
  SELECT @CandidateLinkID = LinkID from CandidateMaster CM With(NOLOCK) Where CM.CandidateID = @CandidateID;

  INSERT INTO @CandidateIDs(CandidateID)
  Select CandidateID from CandidateMaster CM With(NOLOCK) Where LinkID =  @CandidateLinkID ;
  
  SET @PNo = CAST(@PageNo as INT);      
  SET @PSize = CAST(@PageSize as INT);      
  IF @PNo = 0              
  BEGIN              
   SET @PNo = 50;              
  END;              
              
  SELECT @FirstRec = (@PNo - 1) * @PSize;      
      
  --------------------- CompanyID = @CompanyID (Include SourcePros and SourceAbled) jmart      
  ----IF @CompanyID IS NULL     
  ----BEGIN      
  ----  SET @CompanyID  = 1      
  ----END      
      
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
        
          
  IF @CityIDs IS NULL OR @CityIDs = '0'           
  BEGIN          
   SET @CityIDs = '';          
  END          
        
  
  IF @StateIDs IS NULL OR @StateIDs = '0'        
  BEGIN          
   SET @StateIDs = '';          
  END          
      
        
  IF @RemoteOptionTypeID = ''          
  BEGIN          
   SET @RemoteOptionTypeID = NULL          
  END          
          
          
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
       
  IF Object_ID('tempdb.dbo.#FinalRequirementList')IS NOT NULL      
  BEGIN      
        DROP TABLE #FinalRequirementList;      
  END          
      
  CREATE TABLE #BasicSearchRequirement (RequirementID INT, ID INT, SortID int default(0));         
         
          
  Declare @emea varchar(50), @RegionClientID INT = null, @CountryID int = 0 ;        
  Set @emea = (Select top 1 keyvalue FROM appconfig where keytext='KeyWord.EMEARegion')     
    
  IF (EXISTS(SELECT 1 FROM SearchRegionMapping WITH(NOLOCK)     
                                    WHERE LOWER(RegionName) = LOWER(@RegionName) AND IsActive = 1) and @RegionName not in ('emea'))    
  BEGIN    
      -- Select 'aaaaaaaaaaaaaaaaaaaaa'    
        SELECT @RegionClientID = ClientID, @CompanyID = CompanyID, @CountryID = CountryID 
		FROM SearchRegionMapping WITH(NOLOCK)     
        WHERE LOWER(RegionName) = LOWER(@RegionName) AND IsActive = 1    
    
        INSERT INTO #BasicSearchRequirement(RequirementID, ID  )         
        Select RequirementID, @SCNT  
		from [dbo].[UDF_RegionWiseJobs](@RegionClientID, @CompanyID, @CountryID)    
        SET @IsIncludeDEJobs = 0    
  END    
  ELSE IF (LOWER(@RegionName) = LOWER(@emea) and @RegionName = 'emea')    
  BEGIN    
      -- Select 'dddddddddddddddd'    
        INSERT INTO #BasicSearchRequirement(RequirementID, ID  )         
        Select RequirementID, @SCNT  from [dbo].[UDF_EMEARegionJobs]()    
        SET @IsIncludeDEJobs = 0    
  END    
  ELSE IF @RegionName  = ''    
  BEGIN    
      --Select 'sssssssssssss'    
      INSERT INTO #BasicSearchRequirement(RequirementID, ID  )         
      Select RequirementID, @SCNT  from [dbo].[UDF_CompanyWiseJobs](@CompanyID)    
    
      SET @IsIncludeDEJobs = CASE WHEN @CompanyID = 0 OR @CompanyID IS NULL THEN 1 ELSE 0 END    
   END      
        
          
   --==========================================================              
  --by ClientID              
  --==========================================================              
  IF @ClientID IS NOT NULL AND @ClientID > 0         
  BEGIN         
    SET @SCNT = @SCNT + 1      
      
    INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
    SELECT RM.RequirementID, @SCNT           
    FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM.RequirementID          
    WHERE  RM.ClientID = @ClientID and tmp.ID = (@SCNT - 1)      
      
  END             
          
  --==========================================================              
  --by Category              
  --==========================================================              
  IF @CategoryID IS NOT NULL          
  BEGIN         
    SET @SCNT = @SCNT + 1      
      
          
    INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
    SELECT RM.RequirementID, @SCNT           
    FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID = RM.RequirementID          
    INNER JOIN Categorymaster cat WITH (NOLOCK)          
     ON cat.CategoryID = RM.CategoryID          
    CROSS APPLY (SELECT value AS CategoryID      
            FROM STRING_SPLIT(@CategoryID, ',')) ST      
    WHERE  cat.CategoryName = ST.CategoryID and tmp.ID = (@SCNT - 1)      
     OPTION (maxrecursion 0);      
      
SET @IsIncludeDEJobs = 0    
    
  END          
        
      
  --==========================================================              
  --Remote Option type              
  --==========================================================              
          
  IF @RemoteOptionTypeID IS NOT NULL          
  BEGIN         
  ----SELECT '--Remote Option type  '      
    SET @SCNT = @SCNT + 1      
        
    INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
    SELECT RM.RequirementID, @SCNT      
    FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID = RM.RequirementID          
    LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK)          
     ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID      
    CROSS APPLY (SELECT value AS RemoteOptionTypeID      
            FROM STRING_SPLIT(@RemoteOptionTypeID, ',')) ST      
    WHERE  ROTM.RemoteOptionTypeID = ST.RemoteOptionTypeID      
    and tmp.ID = (@SCNT - 1)      
     OPTION (maxrecursion 0);      
          
    Set @IsIncludeDEJobs = 0    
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
    ---SELECT '--By Location 1 '      
      
    SET @SCNT = @SCNT + 1      
          
      
    INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
    SELECT RM.RequirementID, @SCNT        
     FROM RequirementMaster RM WITH (NOLOCK)        
         INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM.RequirementID          
         INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID          
         INNER JOIN vw_SC_AddressDetail RLOC WITH (NOLOCK) ON RL.AddressID = RLOC.AddressID          
     WHERE RLOC.CountryName = @CountryName and tmp.ID = (@SCNT - 1)    
     
   END          
   ELSE          
   BEGIN       
    ----SELECT '--By Location 1 else '      
         
    SET @SCNT = @SCNT + 1      
           
     INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
           
     SELECT RM.RequirementID,   @SCNT            
     FROM RequirementMaster RM WITH (NOLOCK)          
     INNER JOIN #BasicSearchRequirement tmp          
      ON tmp.RequirementID = RM.RequirementID AND tmp.ID = (@SCNT - 1)         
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
           
    INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
           
    SELECT          
     RM.RequirementID, @SCNT          
    FROM RequirementMaster RM WITH (NOLOCK)          
    INNER JOIN #BasicSearchRequirement tmp          
     ON tmp.RequirementID = RM.RequirementID AND tmp.ID = (@SCNT - 1)             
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
    WHERE CONTAINS(JT.JobTitleText, @Keywords) AND tmp.ID = (@SCNT - 1)          
      )      
     INSERT INTO #BasicSearchRequirement(RequirementID  , ID, SortID)      
      Select RequirementID,   ID, SortID      
      FROM Keys      
            
    --  UNION       
    --SELECT       
    -- RM11.RequirementID, @SCNT ID,  0 SortID       
    --FROM RequirementMaster RM11 WITH (NOLOCK)          
    --INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM11.RequirementID          
    --WHERE CONTAINS(RM11.RequirementJobDescription, @Keywords)        
    --    AND NOT EXISTS(Select 1 from Keys Where Keys.RequirementID = RM11.RequirementID)      
      
      
  END          
      
   ---------- Filter by Experiance -------------------      
       IF (@ExperienceIDs IS NOT NULL and @ExperienceIDs <> '' )      
       BEGIN      
            DECLARE @MinExp1 INT = NULL,    
             @MaxExp1 INT = NULL    
                
            Select @MinExp1 = Min(MinExperience) ,    
                    @MaxExp1 = Max(MaxExperience) from [dbo].ExperienceLevelMaster EM WITH(NOLOCK)     
            CROSS APPLY (SELECT value AS ExperienceID    
            FROM STRING_SPLIT(@ExperienceIDs, ',')) Exps    
                    Where EM.ExperienceID = Exps.ExperienceID    
    
                
    
            ------- Rangam Jobs ----------------------    
            SET @SCNT = @SCNT + 1    
            INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
            SELECT            
                 RM.RequirementID, @SCNT ID          
                FROM RequirementMaster RM WITH (NOLOCK)          
                INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM.RequirementID          
                WHERE   tmp.ID = (@SCNT - 1)     
                AND EXISTS(Select 1 from AIDATALAKE.dbo.RequirementSMetaData RMD WITH (NOLOCK) WHERE SourceID <>3       
                       AND (  RMD.MinExp2>=@MinExp1  AND  RMD.MaxExp2<=@MaxExp1  )     
                       AND RMD.RequirementID = RM.RequirementID)      
    
    
    
       END      
      
       ---------- Filter by Education -------------------      
       IF @Education IS NOT NULL AND @Education <> '""'       
       BEGIN     
	   
         DECLARE @EducationText VARCHAR(350)=NULL;

            SELECT @EducationText =
                '(' + STRING_AGG('"' + HighestDegree + '"', ' OR ') + ')'
            FROM HighestDegreeMaster
            WHERE HighestDegreeID IN (SELECT VALUE FROM STRING_SPLIT(@Education, ','));
            ------- Rangam Jobs ----------------------    
            SET @SCNT = @SCNT + 1    
            INSERT INTO #BasicSearchRequirement(RequirementID  , ID)      
            SELECT            
                 RM.RequirementID, @SCNT ID          
                FROM RequirementMaster RM WITH (NOLOCK)          
                INNER JOIN #BasicSearchRequirement tmp ON tmp.RequirementID = RM.RequirementID          
                WHERE   tmp.ID = (@SCNT - 1)     
                AND Contains(RM.RequirementJobDescription,@EducationText)      
            
    
    
        END      
      
      
    --SELECT ROW_NUMBER() OVER(PARTITION BY tt.RequirementID ORDER BY tt.RequirementID  ) RN,               
    --      tt.RequirementID, ID, SortID , @SCNT               
    --      FROM #BasicSearchRequirement tt    order by SortID desc      
    --Select * from  #BasicSearchRequirement tt where  ID =  2 order by SortID desc      
----------------------------------------------------------------------------------------------------------      
----------------------------------------------------------------------------------------------------------      
----------------------------------------------------------------------------------------------------------      
--DECLARE  @TotalCount INT = 0       
        
-- SELECT @TotalCount = Count(Distinct RequirementID) FROM #BasicSearchRequirement Where ID = @SCNT;      
-- Select @TotalCount      
----------------------------------------------------------------------------------------------------------      
       
        -----------------------------------------------------        
        -- Filter job collections        
        -----------------------------------------------------        
    
        DECLARE @JC_CNT INT  = 1      
              
        DROP TABLE IF EXISTS #FilteredJobColls;        
        CREATE TABLE #FilteredJobColls (JobCollectionID INT, CreatedDate datetime );       
    
        IF (@CompanyID IS NOT NULL AND @CompanyID > 0)    
        BEGIN    
            GOTO SkipDEJobs;    
        END    
    
        DROP TABLE IF EXISTS #AllJobColls;        
        CREATE TABLE #AllJobColls (JobCollectionID INT, CNT int );     
            
        INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
        SELECT DISTINCT JC.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC WITH (NOLOCK)       
      
       ---------- Filter by StateName -------------------      
       IF @StateIDs != ''      
       BEGIN      
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_State.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC_State WITH (NOLOCK)       
               CROSS APPLY (SELECT value AS State1 FROM STRING_SPLIT(@StateIDs, '#')) ST      
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_State.JobCollectionID and t.CNT = @JC_CNT - 1)      
                AND JC_State.State1 = ST.State1      
      
       END      
         
       ---------- Filter by CityName -------------------      
       IF @CityIDs != ''      
       BEGIN      
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_City.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC_City WITH (NOLOCK)       
               CROSS APPLY (SELECT value AS City1 FROM STRING_SPLIT(@CityIDs, '#')) ST      
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_City.JobCollectionID and t.CNT = @JC_CNT - 1)      
                AND JC_City.City1 = ST.City1      
      
       END      
      
       ---------- Filter by Zipcode -------------------      
       IF @ZipcodeIDs != ''      
       BEGIN      
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_Zipcode.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)       
               CROSS APPLY (SELECT value AS Zipcode1 FROM STRING_SPLIT(@ZipcodeIDs, '#')) ST                    WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_Zipcode.JobCollectionID and t.CNT = @JC_CNT - 1)      
                AND JC_Zipcode.Zipcode1 = ST.Zipcode1      
      
       END      
            
       ---------- Filter by Country -------------------      
       IF (@CountryName IS NOT NULL)          
        BEGIN     
        --Select 'Filter by Country '
            SET @JC_CNT = @JC_CNT + 1;    
            DECLARE @CID INT  = 0     
    
          

          Select @CID = CountryID FROM CountryMaster WITH (NOLOCK) Where CountryName = @CountryName    
          --Select * FROM CountryMaster WITH (NOLOCK) Where CountryName = @CountryName    


          INSERT INTO #AllJobColls (JobCollectionID, CNT)      
          SELECT DISTINCT JC_Country.JobCollectionID , @JC_CNT         
           FROM vw_JobCollectionWithLocationValueIndexed JC_Country WITH (NOLOCK)       
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_Country.JobCollectionID     
                                    and t.CNT = @JC_CNT - 1)     
                    AND EXISTS(Select 1 from JobCollection JbC WITH (NOLOCK)          
                       WHERE Jbc.CountryID = @CID and Jbc.JobCollectionID = JC_Country.JobCollectionID)                     
          
          --Select Count(1) from JobCollection  WITH (NOLOCK)   Where CountryID = 1


        END    
    
    
       ---------- Filter by Keywords -------------------      
       IF @Keywords IS NOT NULL AND @Keywords <> '""'       
       BEGIN      
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_Zipcode.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC_Zipcode WITH (NOLOCK)       
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_Zipcode.JobCollectionID and t.CNT = @JC_CNT - 1)      
                AND EXISTS(Select 1 from JobCollection JbC WITH (NOLOCK)          
                       WHERE CONTAINS(JbC.JobTitle, @Keywords) and Jbc.JobCollectionID = JC_Zipcode.JobCollectionID)      
       END      
      
       ---------- Filter by Experiance -------------------      
       IF (@ExperienceIDs IS NOT NULL and @ExperienceIDs <> '' )      
       BEGIN      
            DECLARE @MinExp INT = NULL,    
             @MaxExp INT = NULL    
                
            Select @MinExp = Min(MinExperience) ,    
                    @MaxExp = Max(MaxExperience) from [dbo].ExperienceLevelMaster EM WITH(NOLOCK)     
            CROSS APPLY (SELECT value AS ExperienceID    
            FROM STRING_SPLIT(@ExperienceIDs, ',')) Exps    
                    Where EM.ExperienceID = Exps.ExperienceID    
    
            ------- Exp Jobs ----------------------    
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_EXP.JobCollectionID , @JC_CNT         
            FROM vw_JobCollectionWithLocationValueIndexed JC_EXP WITH (NOLOCK)       
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_EXP.JobCollectionID and t.CNT = @JC_CNT - 1)      
                AND EXISTS(Select 1 from AIDATALAKE.dbo.RequirementSMetaData RMD WITH (NOLOCK) WHERE SourceID =3       
                       AND ( @MinExp >= RMD.MinExp2  AND @MaxExp <= RMD.MaxExp2 )     
                       AND RMD.RequirementID = JC_EXP.JobCollectionID)      
    
                
       END      
      
       ---------- Filter by Education -------------------      
       IF @Education IS NOT NULL AND @Education <> '""'       
       BEGIN      
            ------- Education Jobs ----------------------    
            SET @JC_CNT = @JC_CNT + 1;      
            INSERT INTO #AllJobColls ( JobCollectionID, CNT)      
            SELECT DISTINCT JC_Edu.JobCollectionID , @JC_CNT         
            FROM JobCollection JC_Edu WITH (NOLOCK)       
                WHERE EXISTS(Select 1 FROM #AllJobColls T WHERE T.JobCollectionID = JC_Edu.JobCollectionID and t.CNT = @JC_CNT - 1)      
                    --AND EXISTS(      
                    --    Select 1 from AIDATALAKE.dbo.RequirementSMetaData RMD WITH (NOLOCK)       
                    --    INNER JOIN AIDATALAKE.[dbo].[EducationMetaData] ed WITH (NOLOCK)       
                    --            ON ed.[RequirementsMetaDataID]=RMD.[RequirementsMetaDataID]      
                    --    WHERE RMD.SourceID =3 AND CONTAINS(ed.DegreeType, @Education)       
                    --    AND RMD.RequirementID = JC_Edu.JobCollectionID)      
                    AND Contains(JC_Edu.JobDescription,@EducationText)    
        END      
      
              
        INSERT INTO #FilteredJobColls(JobCollectionID, CreatedDate)      
        SELECT JC.JobCollectionID, JC.JobScrapedDate  
        FROM JobCollection JC WITH (NOLOCK)
            WHere EXISTS(select 1 FROM #AllJobColls T WITH(NOLOCK) Where T.JobCollectionID = JC.JobCollectionID 
            AND T.CNT = @JC_CNT ) ORDER BY JC.JobScrapedDate

          
         
         
         SkipDEJobs:    
    
        CREATE TABLE #FinalRequirementList (ID INT IDENTITY(1,1) PRIMARY KEY, RequirementID INT, SourceID INT, TotalCount INT  )       
  
  ;with Rlist AS (       
         SELECT ttt.RequirementID, ISNULL(RequirementOpenDate, RM.CreatedDate) as CreatedDate, 1 as SourceID             
                 FROM #BasicSearchRequirement   ttt               
                    INNER JOIN RequirementMaster RM WITH (NOLOCK) on RM.RequirementID = ttt.RequirementID               
                    LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID        
                    INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID 
					                                                    AND RUT.IsTLApproved=1   
				 WHERE ID = @SCNT              
      
                 UNION ALL      
      
                 Select JC.JobCollectionID as RequirementID , JC.CreatedDate, 2 as SourceID      
                 FROM #FilteredJobColls JC  WHERE @IsIncludeDEJobs = 1    
                )      
         INSERT INTO #FinalRequirementList(RequirementID, SourceID, TotalCount)      
     Select RequirementID, SourceID, Count(1) Over() TotalCount        
            FROM Rlist ORDER BY SourceID ASC, CreatedDate DESC        
            OFFSET @FirstRec Rows              
            FETCH NEXT @PSize Rows ONLY              
            OPTION (RECOMPILE);         
      
--SElect * from #FinalRequirementList      
      
              
      
          
  SELECT          
      CASE WHEN k.SourceID = 1 THEN RM.RequirementID ELSE JC.JobCollectionID END  RequirementID        
     ,RM.RequirementCode          
     ,ISNULL(RM.RemoteOptionTypeID, 0) AS RemoteOptionTypeID          
     ,RemoteOptionTypeName = ROTM.DisplayCaption          
     ,CASE WHEN k.SourceID = 1 THEN JT.JobTitleText ELSE JC.JobTitle END JobTitleText          
     ,CASE WHEN k.SourceID = 1 THEN RD.CreatedDate  ELSE JC.CreatedDate END  CreatedDate          
     ,RM.RequirementOpenDate          
     ,RequirementDuration =          
       CASE          
        WHEN RM.JobTypeID = 5 THEN 'Permanent'          
        ELSE ISNULL(RM.RequirementDuration, '0')          
       END          
     ,RM.RequirementCloseTentativeDate          
     ,CASE WHEN k.SourceID = 1 THEN ISNULL(JobDesc.Summary, RM.RequirementJobDescription) ELSE (JC.JobDescription) END RequirementJobDescriptionText         
         --   Convert(varchar(100), SUBSTRING(REPLACE(REPLACE(REPLACE(dbo.Udf_SC_StripHTML(RM.RequirementJobDescription), '&amp;', ''), '&nbsp;', ''), '\r\n', ''), 1, 310) )         
          
     ,S.SelectionID        
     ,RequirementAddress =       
     CASE WHEN k.SourceID = 1 THEN       
            COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + ISNULL(ZCM.zipcode, '')       
          ELSE        
            COALESCE(JC.CityName + ', ', '') + COALESCE(JC.StateShortName + ' ', '') + ISNULL(JC.zipcode, '') END      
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
     ,ShareUrl =       
        CASE WHEN k.SourceID = 1 THEN       
            (SELECT Top 1 URLName          
            FROM dbo.WebsiteURL WITH (NOLOCK) WHERE URLID = 11)          
           + 'rid=' + LTRIM(STR(RM.RequirementID)) + '&tid=3&cid=' + LTRIM(STR(RM.ClientID))      
           ELSE JC.JVID END      
     ,RM.ClientID          
     ,TalentChannelID = (        
        SELECT TOP 1 TalentChannelID FROM LinkedServerMaster LNK WITH(NOLOCK)         
        WHERE LNK.CompanyID=RM.CompanyID )        
     ,CRTASaved.CandidateRequirementActivityTxnID          
     ,CRTA.JobActivityDate AS ViewDate          
     ,JType.JobTypeText          
     ,DM.DepartmentName          
     ,COM.CountryShortName          
     ,CASE WHEN k.SourceID = 1 THEN SM.StateShortName ELSE JC.StateShortName END as StateShortName         
     ,CASE WHEN k.SourceID = 1 THEN SM.StateName ELSE JC.StateName END as StateName         
     ,CASE WHEN k.SourceID = 1 THEN CM.CityName ELSE JC.CityName END as CityName        
     ,k.TotalCount as TotalCount       
  FROM #FinalRequirementList K WITH (NOLOCK)         
  LEFT JOIN RequirementMaster RM WITH (NOLOCK)  ON k.RequirementID = RM.RequirementID and K.SourceID = 1         
  LEFT JOIN JobCollection JC  WITH (NOLOCK)  ON k.RequirementID = JC.JobCollectionID and K.SourceID = 2      
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)  ON RM.RequirementID = RL.RequirementID          
  LEFT JOIN AddressMASter AM WITH (NOLOCK)  ON RL.AddressID = AM.AddressID          
  LEFT JOIN ZipcodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID          
  LEFT JOIN CityMaster CM WITH (NOLOCK)  ON ZCM.CityID = CM.CityID          
  LEFT JOIN StateMaster SM WITH (NOLOCK) ON CM.StateID = SM.StateID          
  LEFT JOIN CountryMaster COM WITH (NOLOCK)  ON SM.CountryID = COM.CountryID          
  LEFT JOIN JobTitleMASter JT WITH (NOLOCK)  ON RM.JobTitleID = JT.JobTitleID          
  LEFT JOIN JobTypeMaster JType WITH (NOLOCK) ON JType.JobTypeID = RM.JobTypeID          
  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID          
  LEFT JOIN Selection S WITH (NOLOCK)  ON S.RequirementID = RM.RequirementID  AND S.CandidateID = @CandidateID          
  LEFT JOIN SingleSelection SS WITH (NOLOCK)  ON SS.SelectionID = S.SelectionID          
  LEFT JOIN ActionMaster ACM WITH (NOLOCK)  ON ACM.ActionID = SS.ActionID          
  LEFT JOIN CategoryMaster CTM WITH (NOLOCK) ON CTM.CategoryID = RM.CategoryID          
  LEFT JOIN RemoteOptionTypeMaster ROTM WITH (NOLOCK) ON ROTM.RemoteOptionTypeID = RM.RemoteOptionTypeID          
  LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID          
  LEFT JOIN CandidateRequirementActivityTxn CRTA WITH (NOLOCK)      
  ON ((CRTA.RequirementID IS NOT NULL AND CRTA.RequirementID = RM.RequirementID)    
         OR (CRTA.JobCollectionID IS NOT NULL AND CRTA.JobCollectionID = JC.JobCollectionID))        
                AND CRTA.JobActivityTypeID = 4          
                AND CRTA.CandidateID in ( SELECT CandidateID from @CandidateIDs )          
  LEFT JOIN CandidateRequirementActivityTxn CRTASaved WITH (NOLOCK)      
 ON ((CRTASaved.RequirementID IS NOT NULL AND CRTASaved.RequirementID = RM.RequirementID)    
         OR (CRTASaved.JobCollectionID IS NOT NULL AND CRTASaved.JobCollectionID = JC.JobCollectionID))        
                AND CRTASaved.JobActivityTypeID = 2          
                AND CRTASaved.CandidateID in ( SELECT CandidateID from @CandidateIDs )         
  OUTER APPLY(Select  Summary from AIDatalake.dbo.RequirementsMetaData RMD WITH (NOLOCK)       
            WHERE RMD.RequirementID = RM.RequirementID       
        )JobDesc      
      
                 
  ORDER BY ID asc        
        
      
      
         
  --DROP TABLE #BasicSearchRequirement;          
  --DROP TABLE #FinalRequirementList;      
  --DROP TABLE #FilteredJobColls;      
  --DROP TABLE #AllJobColls;      
      
      
      
  ---- Recent Search History Search            
  --IF  @CandidateID IS NOT NULL          
  -- AND @CandidateID > 0          
  --BEGIN          
  -- EXEC usp_RTN_IU_CandidateSearchHistory @CandidateID = @CandidateID          
  --            ,@SearchKeywords = @SaveKeyword          
  --            ,@Zipcode=@ZipCodeIds          
  --            ,@Miles=@Miles          
  --            ,@Cities=@CityIDs          
  --            ,@States=@StateIDs          
                     
  --END          
          
 END TRY          
 BEGIN CATCH          
  EXEC dbo.uspErrorHandling;          
 END CATCH;          
END;

GO

