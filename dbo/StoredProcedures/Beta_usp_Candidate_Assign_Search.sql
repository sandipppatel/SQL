CREATE PROCEDURE [dbo].[Beta_usp_Candidate_Assign_Search]    
--======================================================    
-- Author  : Haresh Kyada    
-- Updated On : 19/10/2018    
-- Description : Fetch Basic Details for Candidate...    
-- Parameters :     
/*    
    Exec [Beta_usp_Candidate_Assign_Search]     
    @CompanyID  = 1    
    ,@OrderBy  = 'ProfileUpdatedOn'+9-    
    ,@SortBy  = 'DESC'    
    ,@SearchString = 'system'    
    ,@USERID = 108    
    
    Exec [Beta_usp_Candidate_Assign_Search] 1,50,'""',NULL,NULL,NULL,12,NULL,NULL,NULL,NULL,NULL,NULL,0,0,0,1081,46061,1,'ProfileUpdatedOn','DESC'    
        
SrNo UpdatedDate   UpdateBy    DESC    
1  24-July-2023  Sandip patel   Get only Old record value from Experience Table. Duplicate Records was showing in Candidate list.     
	2       07-Nov-2023         Shailesh Desai          Get PortalNameID and IsRAR in select CAB ID 10027    
| 3     | Haresh Kyada| 24-AUG-2025  | RangamWorks Group policy apply for role    
3  15-Oct-2023     Drashti Patel get correct result for basic search query
DECLARE    
*/    
--==================================================================    
    @PageNo INT    = 1    
 ,@PageSize INT     = 20    
 ,@SearchString VARCHAR(2000) = '""' --'"Production Manager"'  --(production or manufacturing or HVAC or Construction or building) and (schedule or scheduling or scheduler or planner or planning or demand or forecast or forecasting or inventory) and (ERP or MACPAC or AS400 or SAP)'    
 ,@ZipCode VARCHAR(20)   = ''    
 ,@Miles INT      = 5    
 ,@States VARCHAR(500)   = NULL    
 ,@PortalID INT     = NULL    
 ,@FlagID INT     = NULL    
 ,@ResumePostedStart DATETIME = NULL --'2023-01-01'    
 ,@ResumePostedEnd DATETIME  = NULL --'2023-10-18'    
 ,@MinSalary DECIMAL(9,2)  = NULL    
 ,@MaxSalary DECIMAL(9,2)  = NULL    
 ,@Experiences VARCHAR(20)  = NULL    
 ,@IsRecentlySub BIT    = 0    
 ,@IsHired BIT     = 0    
 ,@IsTSC BIT      = 0  -------IsRAR     
 ,@UserID INT     = 0    
 ,@RequirementID INT    = 0    
 ,@CompanyID TINYINT    = 1    
 ,@OrderBy VARCHAR(50)   = 'Miles'    
 ,@SortBy VARCHAR(5)    = 'DESC'    
 ,@ZIPCodeID INT     = 0      
 ,@CountryID INT              = 1    
AS    
BEGIN    
 BEGIN TRY    
  BEGIN    
   SET NOCOUNT ON;    
   DECLARE @OLat FLOAT,@OLong FLOAT,@IsRemote BIT     
   
   DECLARE @PermissionID INT;      
   SELECT @PermissionID = PermissionID      
 FROM UserPermission WITH (NOLOCK)      
 WHERE UserID = @UserID      
   AND PermissionID = (      
   SELECT KeyValue      
   FROM AppConfig WITH (NOLOCK)      
   WHERE KeyText = 'RangamWorks-Groups'      
   );      
   SET @PermissionID = ISNULL(@PermissionID, 0); 
   
   --=========================================    
   IF (@RequirementID > 0 and (@ZipCode Is null OR @ZipCode = ''))    
   BEGIN    
    SELECT @OLat=zm.Latitude ,@OLong=zm.Longitude ,@IsRemote=ISNULL(rm.IsRemoteLocation,0)    
     ,@ZipCode = ZM.ZipCode     
     ,@CountryID = states.CountryID    
    FROM RequirementMaster rm WITH (NOLOCK)     
    INNER JOIN RequirementLocation RL WITH (NOLOCK)     
     ON RL.RequirementID = RM.RequirementID    
    INNER JOIN AddressMaster AM WITH (NOLOCK)     
     ON am.AddressID=RL.AddressID    
    INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK)     
     ON AM.ZIPCodeID=ZM.ZIPCodeID    
    INNER JOIN CityMaster city WITH(NOLOCK)    
     ON city.CityID=ZM.CityID    
    INNER JOIN Statemaster states WITH(NOLOCK)    
     ON states.StateID=city.StateID    
    WHERE rm.RequirementID=@RequirementID    
   END    
   DECLARE @cnt INT = 1, @TalenShowCaseFlag int = 27 --as per production data    
     DECLARE @RoleID INT = (SELECT RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID)    
         
     IF (@SearchString IS NULL OR @SearchString = '')    
     BEGIN    
      SET @SearchString = '""'    
     END    
   ELSE    
   BEGIN    
    If Patindex('%INFLECTIONAL%', @SearchString) >= 1    
     BEGIN    
      SET @SearchString = REPLACE(REPLACE(REPLACE(REPLACE(@SearchString, '~', ''),   '$', ''), '%', ''), '^', '');    
     END    
     --ELSE    
     --BEGIN    
     -- SET @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)    
     --END    
   END    
      
     IF @FlagID IS NULL     
      BEGIN    
       SET @FlagID=0    
      END    
        IF @PortalID IS NULL     
      BEGIN    
          SET @PortalID = 0     
      END     
      
   DECLARE @DayRange INT=1095    
    IF @ResumePostedStart ='' OR @ResumePostedStart IS NULL    
      BEGIN    
       SELECT @DayRange=Cast(KeyValue as int ) FROM AppConfig WITH(NOLOCK) WHERe CompanyID=@CompanyID AND KeyText='CandidateDetails.DateFilter.DateRange'    
     SET @ResumePostedStart=DateAdd(day,-@DayRange,GETDATE())    
     SET @ResumePostedEnd=GETDATE()    
      END    
       
   SET @ResumePostedStart = @ResumePostedStart + '00:00:00.000'         
   SET @ResumePostedEnd = @ResumePostedEnd + '23:59:59.999'      
    
     DECLARE @FirstRec INT    
         
      
     SELECT @FirstRec = (@PageNo - 1) * @PageSize    
     IF (@OrderBy is null or @OrderBy='')    
      BEGIN    
       SET @OrderBy='ProfileUpdatedOn'    
      END    
      
   ---------------  Commented by Sandip patel on 19April2022    
     ----Delete Temp if Exists    
     IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL    
      BEGIN    
       DROP TABLE #Candidate    
      END    
     IF OBJECT_ID('tempdb..#CandidateS') IS NOT NULL    
      BEGIN    
       DROP TABLE #CandidateS    
      END     
   IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL    
    BEGIN    
     DROP TABLE #tmpZip    
    END     
       
   CREATE TABLE #tmpZip(CandidateID INT,Latitude DECIMAL(9,6),Longitude DECIMAL(9,6),Miles DECIMAL)    
     CREATE TABLE #Candidate(CandidateID INT PRIMARY KEY)    
     CREATE TABLE #CandidateS(SNO INT, CandidateID INT)    
            
     --===first insert all candidate in temp===    
     IF @RoleID IN(19,20)    
      BEGIN    
       SET @PortalID=12 --(SOURCEVETS(VIA QUEST) PORTAL ID)    
      END     
      
     -----==============Insert into Search Query log Table.==================================================    
     DECLARE  @SearchQueryLogIdVal TABLE (SearchQueryLogId INT)    
      
     INSERT INTO @SearchQueryLogIdVal(SearchQueryLogId)     
     EXEC [dbo].[usp_IU_SearchQueryLog]     
      @SearchQueryLogId  = 0,    
      @StoredProcName  = 'Beta_usp_Candidate_Assign_Search',    
      @SearchString = @SearchString,    
      @UserID = @UserID    
      
       IF @CountryID is null     
   BEGIN    
    SET @CountryID  = 0     
   END     
     --==============Insert into Temp Table.==================================================    
      
     IF @IsHired = 1 -- == Search In hired only CandidateMaster Table    
      BEGIN    
     ---- Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021        
       INSERT INTO  #Candidate    
       SELECT DISTINCT hc.CandidateID    
       FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK)     
      INNER JOIN CandidateMaster CM WITH(NOLOCK) on CM.CandidateID = HC.CandidateID    
       WHERE hc.CompanyID=@CompanyID     
     AND ((@CountryID>0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))  
	 AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = CM.CandidateID      
              AND cr.CompanyID = CM.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))      
  )         
      END    
     ELSE    
      BEGIN    
     IF (@ResumePostedStart IS NOT NULL)    
        BEGIN          
      --Select 'IF (@ResumePostedStart IS NOT NULL)'    
      ---- Remove Cast function to Date para. Commected By Sandip patel  on 20/Jan/2021    
      ---- Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021        
           INSERT INTO  #Candidate    
           SELECT CandidateID FROM CandidateMaster CM WITH(NOLOCK)    
         WHERE ProfileUpdatedOn  -----ISNULL(CM.modifieddate , CM.CreatedDate)     
       BETWEEN  @ResumePostedStart and @ResumePostedEnd  --DATEADD(MINUTE,-CAST(@DateMinResumePosted as int), GETDATE()) AND DATEADD(MINUTE,@DateMaxResumePosted, GETDATE())    
         AND CAST(CM.CompanyID as INT ) = CAST(@CompanyID as INT)    
       AND ((@IsTSC = 1 and CM.IsRAR = @IsTSC) OR ((@IsTSC is null or @IsTSC = 0) and 1 = 1))  -----CM.IsRAR = @IsTSC      
         AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)    
       AND ((@CountryID>0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))
	   AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = CM.CandidateID      
              AND cr.CompanyID = CM.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))      
  )         
      END    
     ELSE    
      BEGIN    
      ---- Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021        
       INSERT INTO #Candidate     
         SELECT CM.CandidateID    
         FROM CandidateMaster CM WITH (NOLOCK)             WHERE CM.CompanyID=@CompanyID    
       AND ((@IsTSC = 1 and CM.IsRAR = @IsTSC) OR ((@IsTSC is null or @IsTSC = 0) and 1 = 1))  -----CM.IsRAR = @IsTSC      
         AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)    
       AND ((@CountryID>0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))    
	   AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = CM.CandidateID      
              AND cr.CompanyID = CM.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = CM.CandidateID        
              AND cr.CompanyID = CM.CompanyID        
        ))      
  )         
      END    
      END    
    
     --====end of insert temp================    
     --SELECT Count(1) FROM #Candidate T --WHERE T.CandidateID     = 1071843    
     INSERT INTO #CandidateS(SNO, CandidateID)    
     SELECT @CNT AS SNO, CandidateID FROM #Candidate s      
    
   IF(@FlagID=@TalenShowCaseFlag)    
    BEGIN    
     INSERT INTO #Candidate    
       SELECT DISTINCT hc.CandidateID    
       FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK)     
       WHERE hc.CompanyID=@CompanyID    
    
     INSERT INTO #CandidateS(SNO, CandidateID)    
     SELECT DISTINCT @cnt, CF.CandidateID FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK)     
      INNER JOIN  CandidateFlag cf WITH (NOLOCK)  ON cf.CandidateID=hc.CandidateID    
       WHERE cf.FlagID =@TalenShowCaseFlag--talen show case flag    
    END    
   ---=========Portal ID====================    
   IF @PortalID > 0     
      BEGIN    
     SET @cnt=@cnt+1    
       INSERT INTO #CandidateS(SNO, CandidateID)    
       SELECT DISTINCT @cnt,CP.CandidateID    
       FROM CandidatePortal CP WITH (NOLOCK)            
       WHERE CP.CompanyID=@CompanyID    
       AND CP.PortalNameID= @PortalID    
       AND CP.CompanyID = @CompanyID       
     AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CP.CandidateID)         
      END    
   ---=========Portal ID====================    
     -----===Search By Candidate Flag =====================================================================================    
     IF @FlagID>0    
      BEGIN    
       IF @FlagID=10 -- ALL FLAG Filter     
        BEGIN    
        ----FlagID FlagName    
        ----4 Archive     
        ----5 Hotlist     
        ----8 Not hireable     
        ----9 RangamH1     
        ----10 All     
        ----11 Unsubscribe     
        ----12 From RCI     
        ----17 Anniversary     
        ----18 Pipeline     
        ----19 Veteran/Milltary    
        IF @RoleID in(1, 2, 5, 6, 9, 14 )    
         BEGIN    
          SET @cnt=@cnt+1             
          INSERT INTO  #CandidateS(SNO, CandidateID)    
          SELECT DISTINCT @cnt, cf.CandidateID    
          FROM CandidateFlag cf WITH (NOLOCK)      
           WHERE FlagID in(4,5,8,9,11,17,18,19)    
            AND CompanyID=@CompanyID    
            AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)    
                
         END    
        ELSE    
         BEGIN    
          SET @cnt=@cnt+1             
          INSERT INTO  #CandidateS(SNO, CandidateID)    
          SELECT DISTINCT @cnt, CF.CandidateID    
          FROM CandidateFlag cf WITH (NOLOCK)      
           WHERE FlagID in(4,5,9,17,18,19)    
            AND CompanyID=@CompanyID    
            AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)    
         END    
        END    
       ELSE    
        BEGIN    
         SET @cnt=@cnt+1    
            
         INSERT INTO  #CandidateS(SNO, CandidateID)    
         SELECT DISTINCT @cnt, CF.CandidateID    
         FROM CandidateFlag cf WITH (NOLOCK)      
          WHERE FlagID = @FlagID     
           AND CompanyID=@CompanyID     
           AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = cf.CandidateID)         
         AND (( @FlagID in (14,8,11,4)  AND 1=1)    
            OR (@FlagID not in (14,8,11,4)      
            AND NOT EXISTS(Select 1 from CandidateFlag cf1 WITH (NOLOCK) where cf1.FlagID in (14,8,11,4)      
                and  cf.CandidateID = cf1.CandidateID)))    
       IF(@FlagID=@TalenShowCaseFlag)    
        BEGIN    
         INSERT INTO  #CandidateS(SNO, CandidateID)    
         SELECT DISTINCT @cnt, CF.CandidateID FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK)     
INNER JOIN  CandidateFlag cf WITH (NOLOCK)  ON cf.CandidateID=hc.CandidateID    
           WHERE cf.FlagID =@TalenShowCaseFlag--talen show case flag    
        END           
        END    
      END    
     ----======Search By Recently Submission ================================    
     IF @IsRecentlySub=1    
      BEGIN    
       SET @cnt=@cnt+1           
       INSERT INTO  #CandidateS(SNO, CandidateID)         
       SELECT DISTINCT @cnt, CandidateID FROM Selection S WITH (NOLOCK)    
        INNER JOIN MultipleSelection MS WITH (NOLOCK) ON Ms.SelectionID = s.SelectionID    
        WHERE ms.ActionTaken = 3    
         AND ms.ActionTakenDate BETWEEN DATEADD(MONTH, - 1, GETDATE())    
         AND GETDATE()    
         AND s.CompanyID = @CompanyID      
         AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = S.CandidateID)         
                 
      END    
     ----======Search By Experience ================================    
      
      --1, "Less than 1 Year"    
              --2, "1+ to 2 Years"     
              --3, "2+ to 5 Years"     
              --4, "5+ to 7 Years"     
              --5, "7+ to 10 Years"    
              --6, "more than 10 Years"     
      IF @Experiences IS NOT NULL AND @Experiences<>''    
      BEGIN    
       SET @cnt=@cnt+1    
      
       --IF OBJECT_ID('tempdb..#TmpExp') IS NOT NULL    
       --   BEGIN    
       --   DROP TABLE #TmpExp;    
       --   END;    
          --CREATE TABLE #TmpExp    
    
          DECLARE @TmpExp TABLE     
          (ID    INT,    
           DATA  INT,    
           MinVl INT,    
           MaxVl INT    
          );    
          INSERT INTO @TmpExp    
         SELECT *,    
            CASE    
            WHEN DATA = 1    
            THEN 0    
            WHEN DATA = 2    
            THEN 1    
            WHEN DATA = 3    
            THEN 2    
            WHEN DATA = 4    
            THEN 5    
            WHEN DATA = 5    
            THEN 7    
            WHEN DATA = 6    
            THEN 10    
            END MinVl,    
            CASE    
            WHEN DATA = 1    
            THEN 1    
            WHEN DATA = 2    
            THEN 2    
            WHEN DATA = 3    
            THEN 5    
            WHEN DATA = 4    
            THEN 7    
            WHEN DATA = 5    
            THEN 10    
            WHEN DATA = 6    
            THEN 100    
            END MaxVl    
         FROM DBO.Split(@Experiences, ',');    
           
             
            
      
       INSERT INTO #CandidateS(SNO, CandidateID)      
       SELECT DISTINCT @cnt, CR.CandidateID    
       FROM ExperienceDetail ed WITH(NOLOCK)    
        INNER JOIN ResumeExperiences RS WITH(NOLOCK)     
         ON rs.ExperiencesID=ed.ExperiencesID    
        INNER JOIN CandidateResume cr WITH(NOLOCK)     
         ON cr.ResumeID=rs.ResumeID    
         WHERE  ed.CompanyID=@CompanyID    
         AND EXISTS    
              (    
              SELECT 1    
              FROM @TmpExp    
              WHERE ed.TotalYears >= MinVl    
                AND ed.TotalYears <= MaxVl    
              )    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID);    
      
                  
      END    
     ----===END OF EXPERIENCES    
     ----====ZIPCODES AND MILES RADIUS======================    
     DECLARE @GEO1 GEOGRAPHY    
         
   IF ( @ZipCode <> '' and @ZipCode <> '0'  and  @ZipCode IS NOT NULL)    
      BEGIN    
         
      IF @ZipcodeID > 0     
    BEGIN    
     IF EXISTS(Select 1 from ZipcodeMaster WITH(NOLOCK) WHERE ZipcodeID =@ZipcodeID)    
      BEGIN    
        SELECT  @Zipcode   = ZipCode  from ZipcodeMaster WITH(NOLOCK) WHERE ZipcodeID =@ZipcodeID    
      END    
    END    
       DECLARE @StartLatitude FLOAT    
       DECLARE @StartLongitude FLOAT    
        SET @cnt=@cnt+1    
      
       --==Add Condition for @Mile is Zero then handle minimum Miles = 5    
       --- Below Code added by Sandip patel at 2023-06-27 due to make seperate for filtering the by Zipcodeid and Zipcode.     
       IF @ZipcodeID  > 0     
     BEGIN    
        SELECT @StartLatitude = Latitude,@StartLongitude = Longitude    
         FROM Zipcodemaster ZM WITH (NOLOCK)    
       INNER JOIN CityMaster CM WITH(NOLOCK)    
        ON CM.CityID=ZM.CityID    
       INNER JOIN StateMaster SM WITH(NOLOCK)    
        ON SM.StateID=CM.StateID             
         WHERE ZipCode = @Zipcode    
       AND ZipcodeID = @ZipcodeID     
         -- Added By sweta rana 21 feb 2023 -- search with Zipcode 55420 with string gave 2 candidates for 2 years     
          AND ((@CountryID > 0 and SM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))     
     END     
     ELSE     
     BEGIN    
      SELECT @StartLatitude = Latitude,@StartLongitude = Longitude    
         FROM Zipcodemaster ZM WITH (NOLOCK)    
       INNER JOIN CityMaster CM WITH(NOLOCK)    
        ON CM.CityID=ZM.CityID    
       INNER JOIN StateMaster SM WITH(NOLOCK)    
        ON SM.StateID=CM.StateID             
         WHERE ZipCode = @Zipcode    
          AND ((@CountryID > 0 and SM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))     
         
     END    
    
     IF @StartLatitude is not null AND @StartLatitude <> 0 and @Miles > 0    
     BEGIN    
             
          
      
       SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END    
      
            
    
       INSERT INTO #CandidateS(SNO, CandidateID)    
       SELECT @cnt, CandidateID    
        FROM CandidateContactTxn CM WITH (NOLOCK)      
         INNER JOIN AddressMaster AM WITH (NOLOCK)     
          ON AM.AddressID=CM.AddressID    
         INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)     
          ON  ZM.ZIPCodeID=AM.ZIPCodeID    
         WHERE CM.CompanyID=@CompanyID            
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CM.CandidateID)    
          AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES    
     END     
     ELSE    
     BEGIN     
      INSERT INTO #CandidateS(SNO, CandidateID)    
        SELECT @cnt, CandidateID    
        FROM CandidateContactTxn CM WITH (NOLOCK)      
         INNER JOIN AddressMaster AM WITH (NOLOCK)     
          ON AM.AddressID=CM.AddressID    
         INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)     
          ON  ZM.ZIPCodeID=AM.ZIPCodeID    
       INNER JOIN CityMaster CTM WITH(NOLOCK)    
        ON CTM.CityID=ZM.CityID    
       INNER JOIN StateMaster SM WITH(NOLOCK)    
        ON SM.StateID=CTM.StateID    
         WHERE CM.CompanyID=@CompanyID    
        AND  ZM.ZipCode = @Zipcode    
        AND ((@CountryID > 0 and SM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))             
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CM.CandidateID)    
    
    
     END    
    
     -------- Relocation code Commented. 08/Jan/2021    
     /*       
          UNION      
        SELECT @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK)     
       INNER JOIN StateMaster SMS WITH(NOLOCK)    
        ON SMS.StateID = CRLCM.StateID    
       WHERE SMS.StateID IN (Select StateID from vw_AddressDetail Where ZIPCode = @ZipCode)    
        AND CRLCM.CompanyID=@CompanyID    
        AND SMS.CountryID=@CountrysID     
        AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)    
        UNION      
        SELECT @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK)     
       INNER JOIN CityMaster city WITH(NOLOCK)    
        ON city.CityID = CRLCM.CityID    
       INNER JOIN StateMaster SMS WITH(NOLOCK)    
        ON SMS.StateID = city.StateID    
       WHERE city.CityID IN (Select CityID from vw_AddressDetail Where ZIPCode = @ZipCode )    
        AND SMS.CountryID=@CountrysID    
        AND CRLCM.CompanyID=@CompanyID    
        AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)    
        */    
    
       --SELECT @cnt, CandidateID    
       -- FROM CandidateContactTxn CM WITH (NOLOCK)      
       --  INNER JOIN AddressMaster AM WITH (NOLOCK)     
       --   ON AM.AddressID=CM.AddressID    
       --  INNER JOIN #tmpZip ZM WITH (NOLOCK)      
       --   ON  ZM.ZIPCodeID=AM.ZIPCodeID    
       --  WHERE CM.CompanyID=@CompanyID    
       --   AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CM.CandidateID)    
      
       --DROP TABLE #tmpZip    
    
      END    
     ----=-==END OF ZIPCODE AND MILES======================================    
      
     ----===EXCLUDE CANDIDATE NOT IN THIS STATE    
     IF @States IS NOT NULL AND @States <> ''    
      BEGIN    
       SET @cnt=@cnt+1    
      
       INSERT INTO #CandidateS(SNO, CandidateID)     
         
        SELECT @cnt, sm.CandidateID FROM [dbo].[View_Candidate_Address]  sm WITH(NOLOCK)     
       WHERE SM.StateName IN (Select Data from dbo.Split(@States,','))    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = sm.CandidateID)    
          
      UNION     
        SELECT Distinct @cnt, CRLCM.CandidateID FROM CandidateRelocation CRLCM WITH(NOLOCK)     
         INNER JOIN CityMaster City WITH (NOLOCK)     
          ON City.CityID = CRLCM.CityID    
         INNER JOIN StateMaster SMS WITH(NOLOCK)    
          ON SMS.StateID = City.StateID    
       LEFT JOIN StateMaster SM WITH (NOLOCK)     
          ON SM.StateID=CRLCM.StateID    
         WHERE (SMS.StateName IN (Select Data from dbo.Split(@States,','))    
        OR SM.StateName IN (Select Data from dbo.Split(@States,',')))    
          AND CRLCM.CompanyID=@CompanyID    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLCM.CandidateID)    
      
           
      END    
     ----==END OF CANDIDATE FROM STATES    
     ----===EXCLUDE CANDIDATE NOT IN THIS SALARY RANGE    
     IF @MinSalary IS NOT NULL  AND @MinSalary<>0    
      BEGIN    
       SET @cnt=@cnt+1    
      
       IF @MaxSalary IS NULL OR @MaxSalary=0    
        BEGIN    
         SET @MaxSalary=999999    
        END    
      
       INSERT INTO  #CandidateS(SNO, CandidateID)      
       SELECT DISTINCT @cnt, CandidateID FROM CandidateSalary CS WITH(NOLOCK)    
        WHERE CS.MinSalary>=@MinSalary AND CS.MaxSalary<=@MaxSalary          
         AND CS.CompanyID=@CompanyID    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CS.CandidateID)    
      
      END    
     ----===SEARCH KEYWORDS STRING===========================================    
     IF @SearchString IS NOT NULL AND @SearchString <> '' AND @SearchString <> '""'    
      BEGIN    
       SET @cnt=@cnt+1    
           
     --Print 'Search string'    
       INSERT INTO  #CandidateS(SNO, CandidateID)      
       select CNT,CandidateID FROM (    
     SELECT @cnt as CNT, CandidateID FROM CandidateResume CR WITH (NOLOCK)  WHERE CONTAINS(ResumeContent, @SearchString)    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID)    
              
       --UNION ON --ON 29-03-2019 Not Search With ZipCode When Enter In Search String    
       --SELECT @cnt,  CCT.CandidateID    
       -- FROM CandidateContactTxn  CCT WITH (NOLOCK)    
       --  INNER JOIN AddressMaster AM With (NOLOCK) on AM.AddressID = CCT.AddressID    
       --  INNER JOIN ZIPCodeMASter With (NOLOCK)  ON ZIPCodeMASter.ZIPCodeID = Am.ZIPCodeID    
       -- WHERE  CONTAINS(ZIPCode, @SearchString)    
       --  AND CCT.CompanyID=@CompanyID    
       --  AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CCT.CandidateID)    
      
       --UNION    
       --SELECT @cnt,  CandidateID FROM CandidateMaster CAM WITH (NOLOCK)     
       -- WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)    
       --  AND CompanyID=@CompanyID    
       --  AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CAM.CandidateID)    
      
          
    
    
       UNION    
     SELECT  @cnt  as CNT,  CandidateID       
       FROM SkillMaster SM WITH (NOLOCK)    
        INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID    
        INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID    
        INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID    
       WHERE EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CR.CandidateID)    
         AND CONTAINS((sm.SkillName), @SearchString)    
    
    
       UNION    
       SELECT @cnt  as CNT,  CandidateID FROM CandidateMaster CBS WITH (NOLOCK)      
          WHERE CONTAINS((Email,FirstName,LastName,Home,Fax,Mobile,Work,WorkExt), @SearchString)    
          AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CBS.CandidateID)    
              
           
       UNION    
       SELECT @cnt  as CNT, CandidateID FROM CandidateAdditionalEmail CAE WITH (NOLOCK)  WHERE CONTAINS(AdditionalEmail, @SearchString)    
        AND CompanyID=@CompanyID    
        AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CAE.CandidateID)  
		
	   UNION                    
        SELECT @cnt  as CNT, VCand.CandidateID FROM [dbo].[vw_CandidateBasicSearch] VCand WITH (NOLOCK)                      
        WHERE CONTAINS(VCand.[CandidateName], @SearchString)                    
        AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = VCand.CandidateID)       
    )x      
      
      END    
      
      
   --====================================================================    
   --Delete Temp if Exists    
       
   IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL    
    BEGIN    
     DROP TABLE #FinalCandidateList    
    END     
    CREATE TABLE #FinalCandidateList (ID INT IDENTITY(1,1) PRIMARY KEY, CandidateID INT, TotalCNT INT, Miles decimal(5,2))      
   ----==================================================================    
   --Select * FROM #CandidateS tt    
    
   --REMOVE Duplicate       
        
   ;WITH CandidateIDs  AS     
   (    
    SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN,     
    tt.CandidateID     
    FROM #CandidateS tt WHERE NOT EXISTS    
       (SELECT 1    
        FROM CandidateNotRehireable c WITH (NOLOCK)     
        INNER JOIN CandidateNotRehireableTxn CNR WITH (NOLOCK)         
         ON c.CandidateNotRehireableID = CNR.CandidateNotRehireableID      
        INNER JOIN RequirementMaster  RM WITH (NOLOCK)     
         ON RM.ClientID = CNR.ClientID         
        WHERE RM.RequirementID = @RequirementID    
        AND C.CandidateID = TT.CandidateID    
       )    
       AND NOT EXISTS (SELECT 1 FROM Selection S WITH(NOLOCK) WHERE S.RequirementID=@RequirementID AND S.CandidateID= TT.CandidateID)    
           
   ),CList as(    
    Select C.CandidateID, Count(1) OVER() as TotalCNT, Miles = CASE WHEN AM1.Latitude IS NOT NULL AND AM1.Latitude <> 0     
       THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AM1.Latitude,0),ISNULL(AM1.Longitude,0), 4326)))/ 1609.344, 2)    
       ELSE 0 END     
     from CandidateIDs C    
      LEFT JOIN candidateCONtacttxn CCT1 WITH (NOLOCK) ON C.CandidateID = CCT1.candidateID        
      LEFT JOIN Beta_vw_AddressDetail AM1 WITH (NOLOCK) ON AM1.addressID = CCT1.addressID    
    WHERE C.RN = @cnt    
      AND ((@FlagID > 0 and 1=1)    
         OR    
         (@FlagID = 0 AND  NOT EXISTS    
         (Select 1 from CandidateFlag CF WITH (NOLOCK)      
        WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=C.CandidateID    
         )))    
    )    
   INSERT INTO #FinalCandidateList(CandidateID, TotalCNT, Miles)    
   Select CC.CandidateID, CC.TotalCNT, CC.Miles FROM CList CC    
   INNER JOIN CandidateMaster CM1 WITH (NOLOCK) ON CC.CandidateID = CM1.CandidateID    
   ORDER BY     
    CASE     
     WHEN @OrderBy = 'Email' AND @SortBy = 'ASC' THEN CM1.Email    
     END ASC    
    ,CASE     
     WHEN @OrderBy = 'Email' AND @SortBy = 'DESC' THEN CM1.Email    
     END DESC    
    ,CASE     
     WHEN @OrderBy = 'FirstName' AND @SortBy = 'ASC' THEN CM1.FirstName    
     END ASC    
    ,CASE     
     WHEN @OrderBy = 'FirstName' AND @SortBy = 'DESC' THEN CM1.FirstName    
     END DESC       
    ,CASE     
     WHEN @OrderBy = 'ProfileUpdatedOn' AND @SortBy = 'ASC' THEN CM1.ProfileUpdatedOn    
     END ASC    
    ,CASE     
     WHEN @OrderBy = 'ProfileUpdatedOn' AND @SortBy = 'DESC' THEN CM1.ProfileUpdatedOn    
     END DESC    
    ,CASE     
     WHEN @OrderBy = 'Miles' AND @SortBy = 'ASC' THEN CC.Miles    
     END ASC    
    ,CASE     
     WHEN @OrderBy = 'Miles' AND @SortBy = 'DESC' THEN CC.Miles       
     END DESC    
   OFFSET @FirstRec Rows    
   FETCH NEXT @PageSize Rows ONLY    
   OPTION (RECOMPILE);    
         
    
    
    --Select * from #FinalCandidateList    
    ---==================================================================    
          
    
        
   SELECT  CM.CandidateID    
    ,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),Email)AS CandidateName        
    ,AM.ZIPCode    
    ,AM.MainAddress    
    ,CM.Email    
    --,CM.Home    
    --,CM.Mobile        
    --,CM.Work    
    ,Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END    
    ,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END    
    ,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END    
        
    ,CM.CreatedDate    
    ,cand.SubmissionHistory    
    ,FLAGS.IsHotListed    
    ,FLAGS.IsDNC    
    ,CM.VerifiedByEmail    
    ,cm.ProfileUpdatedOn    
    ,CJT.JobTypes AS JobType    
    ,cm.Relocation    
    ,vm.VisaName    
    ,TotalYears = (Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK)     
        LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID    
         Where RE.ResumeID = CR.ResumeID Order by ExperienceDetailID ASC)    
    ,cs.MinSalary    
    ,cs.MaxSalary    
    ,CandidateSkills=STUFF((    
     SELECT ', ' + sm.SkillName    
     FROM SkillMaster SM WITH (NOLOCK)    
      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID    
      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID    
      INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID    
     WHERE CR.CandidateID = Cm.CandidateID          
     FOR XML Path('')    
     ), 1, 1, '')    
    ,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL     
     LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID    
      WHERE CRL.CandidateID = ttt.CandidateID    
      FOR XML PATH ('')),1,2,'')    
    ,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL     
     LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID     
      WHERE CRL.CandidateID = ttt.CandidateID    
      FOR XML PATH ('')),1,2,'')    
    ,TestName    
    ,QuestionsCorrect    
    ,ElapsedTime    
    ,PercentCorrect    
    ,PercentileRanking    
    ,GlobalAverage    
    ,CandidateLoc=CONCAT( AM.Latitude, ',',AM.Longitude)    
    ,RequirmentLoc=CONCAT( @OLat,',',@OLong )    
    --,Miles=ROUND(ISNULL(zip.Miles,0), 2)    
    ,Miles     
    ,TotalCNT AS TotalCount     
    ,IsTalentShowcase    
    ,CM.IsRAR    
    ,CP.PortalNameID       
    FROM #FinalCandidateList  ttt     
    INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID    
    LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID    
    LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID        
    LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID    
    LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID    
    --LEFT JOIN #tmpZip zip ON zip.ZIPCodeID=AM.ZIPCodeID    
    LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID    
    LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID    
    --LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID    
    --LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID    
    --LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID    
    LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID    
    LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID    
    LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK)    
     ON CF.CandidateID = ttt.CandidateID    
    LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory    
      FROM Selection S WITH (NOLOCK)    
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID    
      WHERE ms.ActionTaken>=3    
      GROUP BY s.CandidateID    
     ) AS cand ON cand.CandidateID = CM.CandidateID    
    LEFT JOIN (SELECT CandidateID    
       ,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed    
       ,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC    
       ,SUM(CASE WHEN cfg.Flagid=27 THEN  1 ELSE 0 END) IsTalentShowcase    
      FROM CandidateFlag cfg WITH (NOLOCK)    
                        WHERE  cfg.FlagID IN( 5,14,27)     
      GROUP BY cfg.CandidateID    
      ) FLAGS on FLAGS.CandidateID=cm.CandidateID    
    LEFT OUTER JOIN ( --addedd for Kenexa result visual display        
     SELECT CandidateID, TestName,QuestionsCorrect,ElapsedTime,PercentCorrect,PercentileRanking,GlobalAverage    
      ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY TestDate DESC) AS row_num    
      FROM CandidateTestResult WITH(NOLOCK)    
     ) AS KenexaResult    
      ON KenexaResult.row_num = 1    
      AND cm.CandidateID = KenexaResult.CandidateID --end for Kenexa result visual display      
    ORDER BY TTT.ID    
    
   DROP TABLE #Candidate    
   DROP TABLE #CandidateS    
   DROP TABLE #FinalCandidateList    
    
     UPDATE SearchQueryLog WITH(UPDLOCK)     
    SET ComplationDate = Getdate()     
    Where SearchQueryLog.SearchQueryLogId in (Select SearchQueryLogId FROM @SearchQueryLogIdVal );    
    
    
   SET NOCOUNT OFF;    
  END    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
  UPDATE SearchQueryLog WITH(UPDLOCK)     
   SET ComplationDate = Getdate()     
    Where SearchQueryLog.SearchQueryLogId in (Select SearchQueryLogId FROM @SearchQueryLogIdVal );    
       
  IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL    
  BEGIN    
   DROP TABLE #FinalCandidateList    
  END     
  IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL    
  BEGIN    
   DROP TABLE #Candidate    
  END     
  IF OBJECT_ID('tempdb..#CandidateS') IS NOT NULL    
    BEGIN    
     DROP TABLE #CandidateS    
    END           
       
    
 END CATCH;    
END

GO

