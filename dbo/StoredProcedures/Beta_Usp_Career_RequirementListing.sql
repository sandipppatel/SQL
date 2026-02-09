--sp_helptext Beta_Usp_Career_Get_JobDetails
CREATE PROCEDURE [Beta_Usp_Career_RequirementListing]              
/*              
 Author  : Drashti Patel              
 Created date : 13th Mar 2019              
 Description : List Of open requirements to display in career.rangam.com              
  Parameters : EXEC  [dbo].[Beta_Usp_Career_RequirementListing] @Keywords = 'developer'              
             
 Changed History              
 SrNo  Updated Date  Updated by     Desc              
 1   29 March 2023  Sweta Rana  Display the req on rangam site only when the IsDisplayOnRangamSite flag is checked true -- Request from Karl CAB-9252              
 2   19 Sept 2023  Sandip Patel Add code for Country Wise filter added for getting the Zipcode, Lat and long.              
 3   22 Feb 2024   Srishti Gaur Add StatusId for getting Job alert for that statusid - CABID:10222              
 4   13 Aug 2024   Vaibhavi Raval / Sandip Patel  - Keep only - Open - Reopen/Modified - On Hold Spotlight call - Pipeline - CAB 10735  
 5   28 Oct 2024   Srishti Gaur CABID:10895    
 6   29 Oct 2024   Vaibhavi - 10895
  
*/              
--DECLARE              
@PageNo      INT          = 1,              
@PageSize    INT          = 20,              
@RadiousID   INT          = NULL,              
@CategoryIds VARCHAR(100) = NULL,-- '4,8,1,',              
@Keywords    VARCHAR(500) =  '', --'.net',              
@CityIDs     VARCHAR(500) = NULL,              
@StateIDs    VARCHAR(500) = NULL,              
@ZipcodeIDs  VARCHAR(500) = NULL,--'94502,12345',              
@JobTypes varchar(100)= '',              
@CountryID INT = 1        
             
AS              
     BEGIN              
         BEGIN TRY              
             SET NOCOUNT ON;              
             DECLARE @FirstRec INT, @SCNT int = 1, @IsZipCode INT = 0;              
    DECLARE @CountryCompanyID INT = 1              
             
    IF(@CountryID <> 0)              
    BEGIN              
    SET @CountryCompanyID = (SELECT CompanyId FROM CountryMaster WITH(NOLOCK) WHERE CountryID = @CountryID)              
    END              
             
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;              
                   
      DECLARE @HighLatitude FLOAT              
      DECLARE @LowLatitude FLOAT              
      DECLARE @HighLongitude FLOAT              
      DECLARE @LowLongitude FLOAT              
      DECLARE @StartLatitude FLOAT              
      DECLARE @StartLongitude FLOAT              
      DECLARE @LatitudeRange FLOAT              
      DECLARE @LongitudeRange FLOAT              
             
     IF OBJECT_ID('tempdb.dbo.#BasicSearchRequirement1')IS NOT NULL              
    BEGIN              
    DROP TABLE #BasicSearchRequirement1              
    END              
             
     IF OBJECT_ID('tempdb.dbo.#TempRequirementIDs')IS NOT NULL              
    BEGIN              
    DROP TABLE #TempRequirementIDs              
    END              
             
    IF OBJECT_ID('tempdb.dbo.#TempZipcode')IS NOT NULL              
    BEGIN              
    DROP TABLE #TempZipcode              
    END                  
             
             CREATE TABLE #BasicSearchRequirement1(RequirementID INT);              
     CREATE TABLE #TempRequirementIDs (RequirementID int)              
             INSERT INTO #BasicSearchRequirement1              
                    SELECT RequirementID          
                    FROM RequirementStatusTxn WITH (NOLOCK)              
                    WHERE (StatusID IN (1,11,13))--and StatusID not in (2) --AND CompanyID = @CountryCompanyID /*Change by Kruti CAB 8781*/              
     --WHERE StatusID IN (1,11)  --AND CompanyID = @CountryCompanyID              
                    UNION                
                    SELECT RST.RequirementID ---, RD.ModifiedDate, rm.CreatedDate              
                    FROM RequirementStatusTxn RST WITH (NOLOCK)              
                         INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID              
                INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID              
   WHERE (((StatusID = 6 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -15, GETDATE())) OR              
   (StatusID = 10 and isnull(RD.ModifiedDate, rm.CreatedDate) > DATEADD(D, -10, GETDATE())))) --AND RM.CompanyID = @CountryCompanyID)              
                         
   --==========================================================              
     --By Country              
      --==========================================================              
      IF @CountryID > 0                  
      BEGIN                    
       INSERT INTO #BasicSearchRequirement1              
                 
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMaster RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       WHERE RM.CountryID = @CountryID              
       set @SCNT = @SCNT+1                
      END              
             
       --==========================================================              
                 
      --==========================================================              
      --by CategoryID          
      --==========================================================              
      IF @CategoryIds IS NOT NULL and @CategoryIds <> ''              
      --IF @CategoryID <> 0              
      BEGIN              
       --Select 'CategoryID not null'              
       INSERT INTO #BasicSearchRequirement1              
                 
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMaster RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       WHERE CategoryID  IN (Select Data from dbo.Split(@CategoryIDs,','))              
       set @SCNT = @SCNT+1                
      END              
             
      --==========================================================              
      --By Location              
    --==========================================================              
      IF @CityIDs IS NOT NULL and @CityIDs<>'' OR @StateIDs IS NOT NULL and @StateIDs<>''              
      BEGIN              
       INSERT #BasicSearchRequirement1              
             
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMASter RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID              
       LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID              
       LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
       LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID              
       LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID              
       Where CM.CityID in (Select DATA from DBO.Split(@CityIDs,','))              
    or SM.StateID in (Select DATA from DBO.Split(@StateIDs,','))              
        --CONTAINS(CM.CityName,@Location)              
        --OR CONTAINS(SM.StateName,@Location)              
                 
             
       set @SCNT = @SCNT+1              
      END              
             
             
             
      --==========================================================              
      --By Zipcode with given mile within a redius              
      --==========================================================              
      IF (@ZipcodeIDs <> '' AND @ZipcodeIDs IS NOT NULL)              
      BEGIN              
    Select ID , DATA INTO #TempZipcode from DBO.Split(@ZipcodeIDs,',')              
    DECLARE @min int = 1, @Zipcod varchar(20) = '';              
      SET @IsZipCode = 1              
    IF (@RadiousID = 0 OR @RadiousID IS NULL)              
        SET @RadiousID = 10              
             
             
    While @min<=(Select Max(ID) from #TempZipcode)              
    BEGIN              
       --PRINT @Zipcode              
      SET @HighLatitude = 0.00              
      SET @LowLatitude = 0.00              
      SET @HighLongitude = 0.00              
SET @LowLongitude = 0.00              
      SET @StartLatitude = 0.00              
      SET @StartLongitude = 0.00              
      SET @LatitudeRange = 0.00              
      SET @LongitudeRange = 0.00              
     --  Select DATA from #TempZipcode Where ID = @min              
                     
        SELECT @StartLatitude = zm.Latitude              
        ,@StartLongitude = zm.Longitude              
       FROM Zipcodemaster zm WITH (NOLOCK)              
      INNER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = zm.CityID              
      INNER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID              
       WHERE zm.ZipCode in (Select DATA from #TempZipcode Where ID = @min)--@ZipcodeIDs              
        AND SM.CountryID = @CountryID              
             
       SET @LongitudeRange = @RadiousID / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)              
       SET @LatitudeRange = @RadiousID / 69.045454545454545454545454545455              
       SET @HighLatitude = @StartLatitude + Sqrt(@RadiousID * @RadiousID / 4766.8999155991)              
       SET @LowLatitude = 2 * @StartLatitude - @HighLatitude              
       SET @HighLongitude = (@StartLongitude + Sqrt(@RadiousID * @RadiousID / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))              
       SET @LowLongitude = 2 * @StartLongitude - @HighLongitude              
                   
                   
        INSERT #BasicSearchRequirement1              
             
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMASter RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       LEFT OUTER JOIN RequirementLocation RL WITH(NOLOCK) ON RM.RequirementID = RL.RequirementID              
       LEFT OUTER JOIN AddressMASter AM WITH(NOLOCK) ON RL.AddressID = AM.AddressID              
       LEFT OUTER JOIN ZIPCodeMASter ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
       LEFT OUTER JOIN CityMaster CM WITH(NOLOCK) ON CM.CityID = ZCM.CityID              
       LEFT OUTER JOIN StateMaster SM WITH(NOLOCK) ON SM.StateID= CM.StateID              
       Where                
       zcm.Longitude BETWEEN @LowLongitude              
           AND @HighLongitude              
          AND ZCM.Latitude BETWEEN @LowLatitude              
           AND @HighLatitude              
                       
        SET @min = @min+1              
       END              
             
       set @SCNT = @SCNT+1              
      END              
             
      --==========================================================              
      --==========================================================              
      --By Jobtitle and Keywords              
      --==========================================================    
	  DECLARE @Txt VARCHAR(MAX) = (select DBO.UDF_Get_RemoveRemoteKeywords(@Keywords))
	 SET @Txt = RTRIM(LTRIM(@Txt))
	--select @Txt,@Keywords

	--IF @Txt = ''
	--BEGIN
	--	SET @Keywords = ''
	--END
	--select @Txt,@Keywords

	IF (@Keywords <> '' AND @Txt = '') 
	  BEGIN
		set @SCNT = @SCNT+1  
	  END

      IF @Keywords IS NOT NULL and @Keywords <> ''
    BEGIN   
	--select 'keyword'
        SET @Keywords =DBO.udf_ProperStringforFullTextSearch(@Keywords)              
             
       INSERT #BasicSearchRequirement1              
                 
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMASter RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID              
       WHERE CONTAINS(JT.JobTitleText,@Keywords)              
                 
       Union                               
       SELECT DISTINCT RM.RequirementID              
       FROM RequirementMASter RM WITH(NOLOCK)              
       INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID              
       LEFT OUTER JOIN JobTitleMASter JT WITH(NOLOCK) ON RM.JobTitleID = JT.JobTitleID              
       WHERE CONTAINS(RM.RequirementJobDescription,@Keywords)              
                           
       set @SCNT = @SCNT+1              
      END; 
             
      --==========================================================              
      --By IsRemote Job              
      --==========================================================              
       --IF @JobTypes > 0              
    --IF (LOWER(@JobTypes) = 'temporaryremote')              
    --BEGIN              
    ----  PRINT '@IsJobRemote';              
    --                 INSERT INTO #BasicSearchRequirement1              
    --                        SELECT DISTINCT              
    --                  RM.RequirementID              
    --                        FROM RequirementMaster RM WITH (NOLOCK)              
    --   INNER JOIN [RequirementRemoteWork] RRW WITH (NOLOCK)  ON RRW.RequirementID = RM.RequirementID              
    --INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID            
    --                        WHERE RM.CompanyID = 1              
    --             AND RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid=1;              
    --                 SET @SCNT = @SCNT + 1;              
    --END              
             
    IF (LOWER(@JobTypes) = 'locationindependent')     --CABID:10895         
    BEGIN              
    --  PRINT '@IsJobRemote';              
     INSERT INTO #BasicSearchRequirement1              
     SELECT DISTINCT              
            RM.RequirementID              
        FROM RequirementMaster RM WITH (NOLOCK)              
   INNER JOIN [RequirementRemoteWork] RRW WITH (NOLOCK) ON RRW.RequirementID=RM.RequirementID              
  INNER JOIN #BasicSearchRequirement1 RT ON RM.RequirementID = RT.RequirementID            
                            WHERE RM.CompanyID = 1              
                                  AND RM.IsRemoteLocation = 1            
                     SET @SCNT = @SCNT + 1;              
    END              
             
             
    --BEGIN              
    ----  PRINT '@IsJobRemote';              
    --                 INSERT INTO #BasicSearchRequirement1              
    --                        SELECT DISTINCT              
    --                               RM.RequirementID              
    --                        FROM RequirementMaster RM WITH (NOLOCK)              
    --                        WHERE RM.CompanyID = 1              
    --                              AND RM.IsRemoteLocation = @JobTypes;              
    --                 SET @SCNT = @SCNT + 1;              
    --END              
             
             
      --==========================================================              
      --==========================================================              
      --Final Compare              
      --==========================================================              
      ;with CTE as(              
        Select  row_number() over(partition by RequirementID  Order by  RequirementID) RN, RequirementID              
       from #BasicSearchRequirement1              
      )              
             
      insert into #TempRequirementIDs                
      Select  CTE.RequirementID from CTE  where RN=@SCNT              
             
             
             
             
             SELECT RM.RequirementID,              
                    RequirementJobDescription = (select dbo.UDF_Get_RemoveRemoteKeywords(RM.RequirementJobDescription)), --CABID:10895                  
                    REPLACE(RM.RequirementDuration, 'Perm', 'Permanent') AS RequirementDuration,              
             JobTitleText =              
       ( CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )              
      then              
      JTM.JobTitleText   
      WHEN (RM.IsRemoteLocation = 1)              
      then              
      JTM.JobTitleText   + ' ('+ ISNULL(CCM.CountryShortName,'US') +'-Location Independent)'              
      ELSE              
      JTM.JobTitleText            
      END              
      )              
     ,              
             
                   
      (              
      CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )              
      then              
      (COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, ''))              
      WHEN RM.IsRemoteLocation = 1 then  ISNULL(CCM.CountryShortName,'US') +'-Location Independent'              
      ELSE              
      COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '')              
      END)              
      as RequirementAddress              
     --CASE WHEN (LOWER(@JobTypes) = 'temporaryremote') THEN (COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '') + ' - Remote')              
     --  WHEN (LOWER(@JobTypes) = 'permanentremote') THEN ' US-Remote'              
     -- ELSE COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+ISNULL(ZCM.ZIPCode, '')              
     -- END) as RequirementAddress              
                    ,              
                   
      --(CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )              
      --then              
      --(COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateName+' ', ''))             
      --WHEN RM.IsRemoteLocation = 1 then ISNULL(CCM.CountryShortName,'US')             
      --ELSE              
      --COALESCE(CM.CityName+', ', '')+COALESCE(SM.StateShortName+' ', '')+COALESCE(CCM.CountryShortName+' ', '')              
      --END)      
  
(  
    CASE   
        WHEN RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 THEN  
           COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + COALESCE(CCM.CountryShortName + ' ', '')            
        WHEN RM.IsRemoteLocation = 1 THEN  
            CASE   
                WHEN JTM.JobTitleText LIKE '%Location Independent%' THEN ''  
                ELSE  COALESCE(CM.CityName + ', ', '') + COALESCE(SM.StateShortName + ' ', '') + COALESCE(CCM.CountryShortName + ' ', '')  
   
            END  
        ELSE  
            COALESCE(CM.CityName + ', ', '') +  
            COALESCE(SM.StateShortName + ' ', '') +  
            COALESCE(CCM.CountryShortName + ' ', '')  
    END  
) AS LocationForJobTitle,  
  
             
                    JT.JobTypeText,              
    Concat(FORMAT(RD.CreatedDate, 'dd'),+' ' + FORMAT(RD.CreatedDate, 'MMM')) AS PostedDate,              
                    COUNT(1) OVER() AS TotalCount,              
                    CM.CityName,              
                    SM.StateName              
             FROM #TempRequirementIDs AS BS WITH (NOLOCK)              
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON BS.RequirementID = RM.RequirementID              
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID              
                  INNER JOIN JobTypeMaster JT WITH (NOLOCK) ON JT.JobTypeID = RM.JobTypeID              
                  LEFT JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID              
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID              
                  LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID              
                  LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
                  LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID              
                  LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID              
      LEFT JOIN [RequirementRemoteWork] RRW WITH (NOLOCK) ON RM.RequirementID=RRW.RequirementID    AND (RRW.IsStartRemoteDueToCovid = 0 OR RRW.IsStartRemoteDueToCovid IS NULL)            -- removed temp Remote location jobs
      LEFT OUTER JOIN CountryMaster CCM WITH (NOLOCK) ON RM.CountryID = CCM.CountryID                    
      Where IsDisplayOnRangamSite=1 -- added by sweta rana to display the req on rangam site only when the flag is checked true              
                     AND (RM.IsRemoteLocation = 0 OR RM.IsRemoteLocation IS NULL) -- removed Remote location jobs
             ORDER BY RM.RequirementID DESC              
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY              
             OPTION(RECOMPILE);              
             
             DROP TABLE #BasicSearchRequirement1;              
             DROP TABLE #TempRequirementIDs;              
            -- DROP TABLE #TempZipcode;              
             
             SET NOCOUNT OFF;              
         END TRY              
         BEGIN CATCH              
             EXEC dbo.uspErrorHandling;              
         END CATCH;              
     END;

GO

