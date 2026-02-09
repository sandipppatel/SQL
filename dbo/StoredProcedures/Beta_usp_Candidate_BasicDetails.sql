

CREATE PROCEDURE [dbo].[Beta_usp_Candidate_BasicDetails]                                  
--===================+=============                                  
-- Author  : Sandip Patel                                  
-- Updated On : 26/11/2015                                  
-- Description : Fetch Basic Details for Candidate...                                  
-- Parameters : Exec [Beta_usp_Candidate_BasicDetails] 1,50, 'dotnet'                                  
-- Exec Beta_usp_Candidate_BasicDetails  1, 50, '""', NULL, NULL, NULL, NULL, 27, NULL, NULL, NULL, NULL, NULL, 0, 0, 0, 1081, 1, 'ProfileUpdatedOn', 'DESC', '0'                                  
/*                                  
| Sr. No. | Changed By     | Changed Date | Description                          
| 1       | Sandip Patel   | 27-Jun-2023  | Added condition for filtering by `@Zipcodeid` and `@Zipcode`.                           
| 2       | Sandip Patel   | 24-Jul-2023  | Retrieved only old record values from the Experience table to avoid duplicate records in candidate list.                           
| 3       | Sunil Jadhav   | 03-Aug-2023  | Limited results to top 20 skills – Request from AI team.                           
| 4       | Sunil Jadhav   | 05-Sep-2023  | Limited to top 20 skills based on Skill Detail Priority Level – Request from AI team.                           
| 5       | Shailesh Desai | 07-Nov-2023  | Included `PortalNameID` and `IsRAR` in SELECT for CAB ID 10027.                           
| 6       | Sandip Patel   | 09-Feb-2024  | Added view `[dbo].[vw_CandidateBasicSearch]` for searching full candidate names. Commented line: `SET @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString)                          
| 7       | Sunil Jadhav   | 13-Feb-2024  | Added a filter based on `IsKeySkill`.                           
| 8       | Kruti Tur      | 11-Mar-2024  | Added `vw_Concluded` join to retrieve past hires (Ex-Employees) – CAB 10271.                           
| 9       | Kruti Tur      | 15-Mar-2024  | Replaced `vw_Concluded` with `vw_Hired` to include past hires (Ex-Employees/Consultants) – CAB 10271.                           
| 10      | Ravisha        | 18-Mar-2024  | Added column `IsMergeCandidate` to check for duplicates – CAB 10269.                               
| 11      | Brijesh Dixit  | 17-Jan-2025  | Change related to CAB 11220.                          
| 12      | Brijesh Dixit  | 17-Jan-2025  | Enhancement under CAB 11220.                          
| 13      | Haresh Kyada   | 19-May-2025  | Show TalentShow case Candidate if marked CAB 11589.                                
| 14      | Aravindhan. R  | 29-May-2025  | Added the code for displaying SA and SP, DE Requirement Matches for the Candidate.                            
| 15      | Deepali P      | 04-Jun-2025  | Hide RangamWorks Candidate from CandidateList as per email from Nish (4/6/2025)                          
| 16      | Haresh Kyada   | 14-AUG-2025  | RangamWorks Group policy apply for role                            
| 17      | Abhishek T     | 23-Sep-2025  | Added Source , ast login date , last call date and preferred communicaiton, flag statuses and added filter created date                            
| 18      | Aravindhan R   | 08-OCT-2025  | Order by for Creation date is added.                
| 19      | Aravindhan R   | 08-OCT-2025  | Order by for Creation date is added.              
| 20      | Sandip Patel   | 20-Oct-2025  | Used Outer Apply instead of Left joining due to geting latest records from table and remove Innter join Candidate statement         
| 21      | Jaimin Patel   | 21-Nov-2025  | Open And Pipeline requirements come from SPMAtch And SAMatch As per Deepali and amitbhai suggested 
| 22      | Sandip Patel   | 02-Jan-2026  | Change Logic for filtering with createddate by parameters @CreatedStartDate and @CreatedEndDate.
| 23      | Sunil Jadhav   | 06-Jan-2026  | TalentShowCase Match Job visibility Issue for DEMatch Count --CAB --12407
| 24      | Sunil Jadhav   | 19-Jan-2026  | Removed duplicate from Result by applying Condition on CandidateResume table 
------------------------------------------------------------------------------------------------------                                  
EXEC Beta_usp_Candidate_BasicDetails                   
    @PageNo                = 1,                  
    @PageSize              = 20,                  
    @SearchString          = NULL,       -- Example: 'phone'                  
    @ZipCode               = NULL,       -- Example: '60142'                  
    @Miles                 = 0,                  
    @States                = '',                   
    @PortalID              = 0,                  
    @FlagID                = 0,                  
    @ResumePostedStart     = '01/01/2024',       -- Example: '2022-11-15'               
    @ResumePostedEnd       = '01/01/2026',       -- Example: '2022-02-13'          @CreatedPostedStart    = NULL,                  
    @CreatedPostedEnd      = NULL,                  
    @MinSalary             = NULL,                  
    @MaxSalary             = NULL,                  
    @Experiences           = NULL,                  
    @IsRecentlySub         = 0,                  
    @IsHired               = 0,                  
    @IsTSC                 = 1,          -- IsRAR                  
    @UserID                = 12476,                  
    @CompanyID             = 1,                  
    @OrderBy               = 'ProfileUpdatedOn',                  
    @SortBy                = 'DESC',                  
    @ZIPCodeID             = 0,                  
    @CountryID             = 1,                  
    @IsKeySkill            = 0;                  
                       
            
*/                        
--DECLARE                                   
 @PageNo INT     = 1                                  
   ,@PageSize INT     = 10                                
   ,@SearchString VARCHAR(2000) = null --'phone'                                  
   ,@ZipCode VARCHAR(20) = null --'60142' --'33311'                                  
   ,@Miles INT      = 0                                
   ,@States VARCHAR(500)   = NULL --'New York'                                  
   ,@PortalID INT     = 0                                  
   ,@FlagID INT     = 0                                  
   ,@ResumePostedStart DATETIME = NULL -- '2022-11-15'                                  
   ,@ResumePostedEnd DATETIME  = NULL -- '2022-02-13'                  
   ,@CreatedStartDate DATETIME=NULL                              
   ,@CreatedEndDate DATETIME =NULL                            
   ,@MinSalary DECIMAL(9,2)  = NULL                                  
   ,@MaxSalary DECIMAL(9,2)  = NULL                                  
   ,@Experiences VARCHAR(20)  = null                               
   ,@IsRecentlySub BIT    = 0                                  
   ,@IsHired BIT     = 0                                  
   ,@IsTSC BIT      = 0  -------IsRAR                                   
   ,@UserID INT     = 0                                  
   ,@CompanyID TINYINT    = 1                            
   ,@OrderBy VARCHAR(50)   = 'ProfileUpdatedOn'                                  
   ,@SortBy VARCHAR(5)    = 'DESC'                                  
   ,@ZIPCodeID INT     = 0                                  
   ,@CountryID INT     = 1                               
   ,@IsKeySkill BIT    = 1                                  
 AS                                  
  BEGIN                                  
   BEGIN TRY                                  
    BEGIN                                  
     SET NOCOUNT ON;                                  
     SET @States = REPLACE(@States, ', ', ',');            
     DECLARE @cnt INT = 1                                  
     Declare @TalenShowCaseFlag int = 27 --as per production data                                  
                                  
     DECLARE @RoleID INT = (SELECT RoleID FROM UserMaster WITH(NOLOCK) WHERE UserID=@UserID)                          
                          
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
                                 
  --IF(@FlagID=@TalenShowCaseFlag)    ---------talen show case flag                                
  --BEGIN                            
  --SET @IsHired = 1                            
  --ENd                            
     IF @IsKeySkill IS NULL                                   
      BEGIN                                  
       SET @IsKeySkill=0                                  
      END                                  
                                        
                                      
   DECLARE @DayRange INT=1095                                  
    IF @ResumePostedStart ='' OR @ResumePostedStart IS NULL                                  
      BEGIN                                  
       SELECT @DayRange = Cast(KeyValue as int )                             
          FROM AppConfig WITH(NOLOCK) WHERe CompanyID = @CompanyID AND KeyText = 'CandidateDetails.DateFilter.DateRange'                                  
          SET @ResumePostedStart=DateAdd(day,-@DayRange,GETDATE())                                  
          SET @ResumePostedEnd=GETDATE()                                  
      END                                  
                              
   SET @ResumePostedStart = @ResumePostedStart + '00:00:00.000'                                       
   SET @ResumePostedEnd = @ResumePostedEnd + '23:59:59.999'  
    IF @CreatedStartDate = '' OR @CreatedStartDate IS NULL                                  
      BEGIN  
           SET @CreatedStartDate = @ResumePostedStart + '00:00:00.000'                               
           SET @CreatedEndDate = @ResumePostedEnd + '23:59:59.999'  
      END
   -- Select   @ResumePostedStart,  @ResumePostedEnd                            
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
     CREATE TABLE #Candidate(CandidateID INT PRIMARY KEY                                  
      --,CONSTRAINT [PK_#FinalCandidateList_PK_154515] PRIMARY KEY CLUSTERED                                   
      -- (                                  
        --       CandidateID ASC                                  
        --      )                                  
       )                                  
     CREATE TABLE #CandidateS (SNO INT, CandidateID INT)                                  
         
                                                   
                                          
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
     @StoredProcName  = 'Beta_usp_Candidate_BasicDetails',                                  
      @SearchString = @SearchString,                                  
      @UserID = @UserID                                  
                                   
 IF @CompanyID = 1                            
 BEGIN                            
  SET @IsTSC = 0                            
 END                            
 ELSE IF @CompanyID = 14                            
 BEGIN                            
  SET @IsTSC = 1                            
 END                            
 IF @CountryID is null                                   
 BEGIN                                  
 SET @CountryID  = 0                                   
 END                                   
     --==============Insert into Temp Table.==================================================                                  
                                    
     IF @IsHired = 1 -- == Search In hired only CandidateMaster Table                                  
      BEGIN                                  
      ---- Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021                              
      -- Print 'Data fetched from Beta_vw_HiredCandidateList hc  WITH(NOLOCK)'                            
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
          );                        
      END                                  
     ELSE                                  
      BEGIN                                  
       IF (@ResumePostedStart IS NOT NULL OR @CreatedStartDate IS NOT NULL)                                  
       BEGIN                                        
       -- Select 'IF (@ResumePostedStart IS NOT NULL)'                                  
       ---- Remove Cast function to Date para. Commected By Sandip patel  on 20/Jan/2021                                  
       ---- Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021                                      
  INSERT INTO  #Candidate                                  
        SELECT CandidateID FROM CandidateMaster CM WITH(NOLOCK)                                  
        --WHERE ProfileUpdatedOn  -----ISNULL(CM.modifieddate , CM.CreatedDate)                                   
        --BETWEEN  @ResumePostedStart and @ResumePostedEnd  --DATEADD(MINUTE,-CAST(@DateMinResumePosted as int), GETDATE()) AND DATEADD(MINUTE,@DateMaxResumePosted, GETDATE())                                  
        WHERE CAST(CM.CompanyID AS INT) = CAST(@CompanyID AS INT)                      
                   
       AND (                      
            (@ResumePostedStart IS NOT NULL AND CM.ProfileUpdatedOn BETWEEN @ResumePostedStart AND @ResumePostedEnd)                      
            OR                      
            (@CreatedStartDate IS NOT NULL AND CM.CreatedDate BETWEEN @CreatedStartDate AND @CreatedEndDate)                      
          )                    
        ---AND CM.IsRAR = @IsTSC                               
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
      );                        
     END                                  
   --ELSE                                  
   -- BEGIN                                  
   ------ Remove DISTINCT Clause from Select Statement. Commected By Sandip patel  on 20/Jan/2021                            
   ---- Select  'IF (@ResumePostedStart IS NULL)'                                 
   --INSERT INTO #Candidate                                   
   -- SELECT CM.CandidateID                                  
   -- FROM CandidateMaster CM WITH (NOLOCK)                                  
   -- WHERE CM.CompanyID=@CompanyID                                  
   -- AND CM.IsRAR = @IsTSC                             
   -- AND NOT EXISTS(SELECT 1 FROM Beta_vw_HiredCandidateList hc  WITH(NOLOCK) Where hc.CandidateID = CM.CandidateID)                                  
   -- AND ((@CountryID>0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))                           
   -- END                                  
      END                                  
                                  
                                       
                                            
                                        
     --====end of insert temp================                                  
     --SELECT Count(1) FROM #Candidate T --WHERE T.CandidateID     = 1071843                                  
     INSERT INTO #CandidateS(SNO, CandidateID)                                  
     SELECT @CNT AS SNO, CandidateID FROM #Candidate s                                    
                              
   IF (@FlagID=@TalenShowCaseFlag)    ---------talen show case flag                                      
    BEGIN                              
        Print '------------ Talen show case flag -------------         '                            
     SET @cnt=@cnt+1                                  
     INSERT INTO #CandidateS(SNO, CandidateID)                                  
     SELECT DISTINCT @cnt, CF.CandidateID FROM  CandidateFlag cf WITH (NOLOCK)                           
        INNER JOIN CandidateMaster CM With(NOLOCK) ON cf.CandidateID = CM.CandidateID                            
       WHERE cf.FlagID =@TalenShowCaseFlag AND CM.CompanyID = @CompanyID                             
        AND ((@CountryID > 0 and CM.CountryID = @CountryID) OR (@CountryID = 0 and 1=1))                               
                                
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
     IF @FlagID>0 and @FlagID <> 27                     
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
       ELSE IF @FlagID <> 27                                    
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
            WHEN DATA = 1 THEN 0                                  
            WHEN DATA = 2 THEN 1                                  
            WHEN DATA = 3 THEN 2                                  
            WHEN DATA = 4 THEN 5                                  
            WHEN DATA = 5 THEN 7                                  
            WHEN DATA = 6 THEN 10                                  
            END MinVl,                                  
            CASE                                  
            WHEN DATA = 1 THEN 1                                  
            WHEN DATA = 2 THEN 2                                  
            WHEN DATA = 3 THEN 5                                  
            WHEN DATA = 4 THEN 7                                  
            WHEN DATA = 5 THEN 10                                  
  WHEN DATA = 6 THEN 100                                  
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
     IF ( @ZipCode <> '' and @ZipCode <> '0'  and  @ZipCode IS NOT NULL)                                  
  BEGIN                                  
   IF @ZipcodeID > 0                                   
   BEGIN                                  
    IF EXISTS(Select 1 from ZipcodeMaster WITH(NOLOCK) WHERE ZipcodeID =@ZipcodeID)                                  
     BEGIN                                  
    SELECT  @Zipcode   = ZipCode  from ZipcodeMaster WITH(NOLOCK) WHERE ZipcodeID =@ZipcodeID                                  
     END                                  
   END                              
    --DECLARE @CountrysID INT=0                                  
    --IF @ZIPCodeID>0 OR @ZIPCodeID IS NOT NULL                                  
    -- BEGIN                                  
    --  SELECT @CountrysID=CountryID                                    
    --  FROM StateMaster SM WITH(NOLOCK)                                  
    --   INNER JOIN CityMaster CM WITH(NOLOCK)                                  
    --    ON CM.stateID=SM.StateID                                  
    --   INNER JOIN ZIPCodeMaster ZM WITH(NOLOCK)                                   
    --      ON  ZM.CityID=CM.CityID                                  
    --    WHERE CM.CompanyID=@CompanyID                                  
    --   AND ZM.ZIPCodeID=@ZIPCodeID                                  
    -- END                                  
    --ELSE                            
    -- BEGIN                                  
    --  SET @CountrysID=1 --USA                 
    -- END                                  
                                  
    ----Delete Temp if Exists                                  
    --IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL                                  
    -- BEGIN                                  
    --  DROP TABLE #tmpZip                                  
    -- END                                   
    --CREATE TABLE #tmpZip (ZIPCodeID INT, Miles DECIMAL )                                  
    ----CREATE NONCLUSTERED INDEX [IX_#tmpZip] ON #tmpZip                                  
    ---- (ZIPCodeID)                                  
                                    
                                    
      DECLARE @GEO1 GEOGRAPHY                                  
      DECLARE @StartLatitude FLOAT                                  
      DECLARE @StartLongitude FLOAT                                  
                                    
      --DECLARE @HighLatitude FLOAT         
      --DECLARE @LowLatitude FLOAT                                  
      --DECLARE @HighLongitude FLOAT                                  
      --DECLARE @LowLongitude FLOAT                                  
      --DECLARE @LatitudeRange FLOAT                                  
      --DECLARE @LongitudeRange FLOAT                                  
                                    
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
                                           
      --Select  @Zipcode, @CountryID, @StartLatitude as Latitude,@StartLongitude as Longitude                                  
                                  
        --AND SM.CountryID=@CountrysID                                  
        --AND (@ZipcodeID>0 AND ZipcodeID=@ZipcodeID)                                  
                                         
        --SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60)                  
        --SET @LatitudeRange = @Miles / 69.045454545454545454545454545455                                  
        --SET @HighLatitude = @StartLatitude + Sqrt(@Miles * @Miles / 4766.8999155991)                                  
        --SET @LowLatitude = 2 * @StartLatitude - @HighLatitude                                  
        --SET @HighLongitude = (@StartLongitude + Sqrt(@Miles * @Miles / (4784.39411916406 * Cos(2 * @StartLatitude / 114.591559026165) * Cos(2 * @StartLatitude / 114.591559026165))))                                  
        --SET @LowLongitude = 2 * @StartLongitude - @HighLongitude                                  
                                    
        SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END                                  
                                    
        --INSERT INTO #tmpZip(ZIPCodeID,Miles)                                  
        --SELECT ZIPCodeID,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2)  AS Miles                                    
        --FROM ZIPCodeMaster  WITH(NOLOCK)                                   
        --WHERE CompanyID=@CompanyID                                   
        --   AND ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) <= @MILES                                  
                                    
        --==EXCLUDES CANDIDATE WHO IS NOT ON ZIPCODE AND MILES RANGE                                  
                                       
      ---- Remove Latitude and Longitude is not null condition. Commected by Sandip patel on 20/Jsn/2021                                  
      ---- AND Latitude IS NOT NULL AND Longitude IS NOT NULL                                  
    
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
                                        
     --UNION                                   
                                            
     --  SELECT @cnt, CRLSM.CandidateID FROM CandidateRelocation CRLSM WITH(NOLOCK)                                   
     --   INNER JOIN StateMaster SM WITH (NOLOCK)                                   
     --    ON SM.StateID=CRLSM.StateID                                  
     --   WHERE SM.StateName IN (Select Data from dbo.Split(@States,','))                                  
     -- AND CRLSM.CompanyID=@CompanyID                                  
     --    AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = CRLSM.CandidateID)                          
                                    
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
     SELECT CNT,CandidateID FROM (                                  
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
                                    
       ----======Search By key skill ================================       
     IF @IsKeySkill = 1                                  
      BEGIN                                  
       SET @cnt=@cnt+1                                         
       INSERT INTO  #CandidateS(SNO, CandidateID)                                       
       SELECT DISTINCT @cnt, CandidateID                                   
        FROM CandidateKeySkillViewLog S WITH (NOLOCK)                                        
    WHERE                                   
          KeySkillPushDate BETWEEN DATEADD(MONTH, - 1, GETDATE())                                  
         AND GETDATE()                                  
       AND  S.CreatedBy= @userID                                          
                                    
         --AND EXISTS (SELECT 1 FROM #Candidate T WHERE T.CandidateID = S.CandidateID)                                       
                                               
      END                                  
      ---DECLARE @TotalCNT INT = 0                                   
      ----IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL                                  
      ----    BEGIN                                  
      ----    DROP TABLE #FinalCandidateList;                                  
      ----    END;                                  
      CREATE TABLE #FinalCandidateList (ID INT IDENTITY(1,1) PRIMARY KEY, CandidateID INT, TotalCNT INT                                   
       --CONSTRAINT [PK_#FinalCandidateList_PK11111111] PRIMARY KEY CLUSTERED                                   
       --       (                                  
       --        ID ASC                                  
       --       )                                  
                                  
              )                                   
                                  
    ---DECLARE @FinalCandidateList TABLE (ID INT IDENTITY(1,1), CandidateID INT, TotalCNT INT)                             
     ----==================================================================                                  
     --REMOVE Duplicate                                    
                                  
   -- Add Here Code to drop temp table. Added by Sandip patel on 20/Jan/2021                                  
      ----DROP TABLE @Candidate;                                  
                                      
     ;WITH CandidateIDs  AS                                   
     (                                  
      SELECT ROW_NUMBER() OVER(PARTITION BY tt.CandidateID ORDER BY tt.CandidateID) RN,                                   
      tt.CandidateID,Sno                                   
      FROM #CandidateS tt                                   
     )                                      
     INSERT INTO #FinalCandidateList(CandidateID, TotalCNT)                                  
     SELECT ttt.CandidateID,                                   
          Count(1) OVER()                                  
     FROM CandidateIDs   ttt                                   
      INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID                                   
     WHERE RN = @cnt AND CM.CompanyID = @CompanyID                                   
        AND ((@FlagID > 0 and 1=1)                                  
          OR                                  
          (@FlagID = 0 AND  NOT EXISTS                                  
          (Select 1 from CandidateFlag CF WITH (NOLOCK)                                    
            WHERE CF.FlagID IN (8,11,14) AND CF.CandidateID=CM.CandidateID  AND CF.CompanyID = @CompanyID                            
          )))                                  
      ORDER BY                                       
        CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN CM.Email                                  
         END ASC,                                  
        CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN CM.Email                                  
         END DESC,                                   
        CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC' THEN CM.FirstName                                  
         END ASC,                                  
        CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN CM.FirstName                                  
         END DESC,                                  
        CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CM.CandidateID                                  
             END DESC,                                  
        CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CM.CandidateID                                  
             END DESC,                                  
        CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN CM.ProfileUpdatedOn                                  
             END ASC,                         
   CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN CM.ProfileUpdatedOn                                  
             END DESC,              
  CASE WHEN @OrderBy = 'ProfileCreatedOn' and @SortBy='ASC'  THEN CM.CreatedDate                                        
             END ASC,                                
     CASE WHEN @OrderBy = 'ProfileCreatedOn' and @SortBy='DESC' THEN CM.CreatedDate                                        
             END DESC                
        OFFSET @FirstRec Rows                             
        FETCH NEXT @PageSize Rows ONLY                                  
        OPTION (RECOMPILE);                                  
                                        
    -- Add Here Code to drop temp table. Added by Sandip patel on 20/Jan/2021                                  
      ----DROP TABLE @CandidateS;                                  
                                   
 ---Key Skill Filter /Result based of Submmited to ----------------------                                    
    SELECT  CM.CandidateID                                  
    ,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName                                      
    ,AM.ZIPCode                                  
    ,AM.MainAddress                                  
    ,CM.Email                                  
    ,Home=CASE WHEN CF.candidateID>0 THEN  'XXX-XXX-' + RIGHT(CM.Home,4) ELSE CM.Home END                                  
    ,Mobile=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Mobile,4) ELSE CM.Mobile END                                  
    ,Work=CASE WHEN CF.candidateID>0 THEN 'XXX-XXX-' + RIGHT(CM.Work,4) ELSE CM.Work END                                  
,CM.CreatedDate                                  
    --,cand.SubmissionHistory                                  
    ,SubmissionHistory = (                                  
     SELECT                     
        COUNT(DISTINCT S.RequirementID) AS UniqueRequirementCount                    
      FROM Selection S WITH (NOLOCK)                    
      INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                    
      WHERE MS.ActionTaken >= 3                    
            AND S.CompanyID = @CompanyID               
            AND CandidateID=cm.CandidateID                      
         GROUP BY S.CandidateID )                                  
    ,IsHired =  CASE WHEN EXISTS (SELECT 1 FROM VW_Concluded vwhrd WITH(NOLOCK)                                   
       WHERE vwhrd.Candidateid = cm.Candidateid AND  vwhrd.EmploymentProjectStatusMasterID Not IN(1,10,11))                                  
          THEN 1                                  
          ELSE                                  
           0 END                                  
    ,FLAGS.IsHotListed                                  
    ,FLAGS.IsDNC                                  
    ,CM.VerifiedByEmail                                  
    ,cm.ProfileUpdatedOn                                  
    ,CJT.JobTypes AS JobType                                  
    ,cm.Relocation                   
    ,CandidateFlags = STUFF((                                  
        SELECT ', ' + FM.FlagName                                  
        FROM CandidateFlag CF WITH (NOLOCK)                                  
        INNER JOIN FlagMaster FM WITH (NOLOCK) ON CF.FlagID = FM.FlagID                                  
        WHERE CF.CandidateID = CM.CandidateID                                  
        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '')                                  
    ,vm.VisaName,                                
     CPC.IsEmail,                                
     CPC.IsOther,                                
     CPC.IsPhone,                              
     CPC.IsSMS as IsSms                      
     ,csm.SourceText as SourceText                                    
     ,CLT.LoginTimeStamp AS LastLoginDate                                    
     ,CCC.LastCallDate As LastCallDate                     
    ,vm.VisaName                                  
    ,TotalYears = (Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK)                                   
        LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID                                  
        INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID=RE.ResumeID
        Where --RE.ResumeID = CR.ResumeID 
		   CR.CandidateID = Cm.CandidateID
		   Order by ExperienceDetailID ASC)              
    ,cs.MinSalary                                  
    ,cs.MaxSalary                                  
    ,CandidateSkills=STUFF((                                  
     SELECT ', ' + sm.SkillName                                  
      FROM SkillMaster SM WITH (NOLOCK)                                  
      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID                                  
      INNER jOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SDPL.SkillDetailID=SD.SkillDetailID                                  
      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID                                  
      INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID                                  
      WHERE CR.CandidateID = Cm.CandidateID                                   
      ORDER BY SDPL.PriorityLevel DESC                                       
      FOR XML Path('')                                  
    ), 1, 1, '')                                  
    ,PreferredCity = STUFF((SELECT ', ' + RCityM1.CityName FROM CandidateRelocation CRL1 WITH(NOLOCK)                                   
      LEFT JOIN CityMaster RCityM1 WITH (NOLOCK) ON RCityM1.CityID = CRL1.CityID                                  
      WHERE CRL1.CandidateID = ttt.CandidateID                                  
      FOR XML PATH ('')),1,2,'')                                  
    ,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL WITH(NOLOCK)                                  
      LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID                                   
      WHERE CRL.CandidateID = ttt.CandidateID                                  
      FOR XML PATH ('')),1,2,'')                                  
                                  
    ,ttt.TotalCNT AS TotalCount                                  
    ,IsTalentShowcase                                  
    ,CandidateJobTitle = (Select top 1 CPE.JobTitle from                                   
    CandidatePastEmployment CPE WITH(NOLOCK) Where CPE.CandidateID =  CM.CandidateID                             
      and CPE.JobTitle IS NOT NULL ORDER BY EndDate DESC      )                                  
    ,CM.IsRAR                                  
    ,CP.PortalNameID                          
    ,IsMergeCandidate = (CASE WHEN EXISTS (SELECT 1 FROM CandidateMergeTxn CMT WITH(NOLOCK)                             
      WHERE CM.CandidateID =  CMT.CandidateID  or CM.CandidateID = CMT.MergedCandidateID)                              
      THEN 0 ELSE                               
         CASE WHEN EXISTS (Select 1 from [CandidateDuplicateProfile] CDP WITH(NOLOCK)                             
           WHERE CDP.CandidateID =  CM.CandidateID                              
      )THEN 1 ELSE 0 END                              
      END)                              
    ,Flags.UnSubscribedSMS                              
    ,CandidateFlagStatus=CF.CandidateID                            
                          
    ,SPMatch = (SELECT COUNT(1)                                   
            FROM ResumeMatch RM WITH (NOLOCK)                                 
                INNER JOIN RequirementMaster R WITH (NOLOCK) ON R.RequirementID = RM.RequirementID        
    INNER JOIN RequirementStatusTxn RSM WITH (NOLOCK)  ON RSM.RequirementID = RM.RequirementID        
            WHERE RM.CandidateID = ttt.CandidateID AND R.CompanyID = 1 AND RSM.StatusID in (1,10))                                      
    ,SAMatch = (SELECT COUNT(1)                                   
            FROM ResumeMatch RM                                                     
                INNER JOIN RequirementMaster R WITH (NOLOCK) ON R.RequirementID = RM.RequirementID            
    INNER JOIN RequirementStatusTxn RSM WITH (NOLOCK)  ON RSM.RequirementID = RM.RequirementID        
            WHERE RM.CandidateID = ttt.CandidateID AND R.CompanyID = 14 AND RSM.StatusID in (1,10))                             
                              
     ,DEMatch = (SELECT COUNT(1)                                   
                  FROM ResumeMatch RM WITH (NOLOCK)
			    INNER JOIN vw_JobCollectionWithLocationValueIndexed DE WITH (NOLOCK)  
				       ON RM.RequirementID=DE.JobCollectionID AND RM.RequirementSourceID=3
        WHERE RM.CandidateID = ttt.CandidateID)                           
                          
    FROM #FinalCandidateList  ttt                                   
      INNER JOIN CandidateMaster CM WITH (NOLOCK) on cm.CandidateID=ttt.CandidateID                  
      LEFT JOIN CandidateSourceMaster csm ON CM.CandidateSourceMasterID = csm.CandidateSourceMasterId               
      OUTER APPLY(              
      SELECT top 1 LoginTimeStamp  FROM CandidateLoginTxn LG WITH (NOLOCK)                 
        WHERE LG.CandidateID = ttt.CandidateID ORDER BY LoginTimeStamp DESC              
      ) AS CLT              
              
              
                                    
                          
      -- Fixed: Get only latest call date per candidate                 
      OUTER APPLY(              
        SELECT top 1 CandidateCallConversationDate  AS LastCallDate   FROM CandidateCallConversationTxn LG WITH (NOLOCK)                 
        WHERE LG.CandidateID = ttt.CandidateID ORDER BY CandidateCallConversationDate DESC              
      ) AS CCC              
              
              
              
      ----LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID                          
      LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID                                      
      LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID                                  
      LEFT JOIN CandidatePortal CP WITH (NOLOCK) ON CP.CandidateID = CM.CandidateID                             
      LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID                                  
      LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID                                
      LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID                                  
      LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID                                  
      LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = ttt.CandidateID                   
                     
      OUTER APPLY(                    
        SELECT CandidateID,                     
               MAX(CAST(IsEmail as INT)) as IsEmail,                     
               MAX(CAST(IsOther as INT)) as IsOther,                     
               MAX(CAST(IsPhone as INT)) as IsPhone,                     
               MAX(CAST(IsSMS as INT)) as IsSMS                    
        FROM CandidatePreferredCommunication CPC WITH (NOLOCK)                
        WHERE CPC.CandidateID = CM.CandidateID                
        GROUP BY CandidateID                    
      ) CPC                
                      
      OUTER APPLY(SELECT CandidateID                                  
                ,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed                                  
                ,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC                                  
                ,SUM(CASE WHEN cfg.Flagid=27 THEN  1 ELSE 0 END) IsTalentShowcase                                
                ,SUM(CASE WHEN cfg.FlagID = 2 THEN 1 ELSE 0 END) AS UnSubscribedSMS                             
        FROM CandidateFlag cfg WITH (NOLOCK)                                  
                          WHERE  cfg.FlagID IN(2,5,14,27) AND cfg.CandidateID = cm.CandidateID                                  
        GROUP BY cfg.CandidateID                                  
        ) FLAGS                                     
              
      Order by ttt.ID                                    
                                  
     SET NOCOUNT OFF;                                  
                                    
  DROP TABLE #Candidate                                  
  DROP TABLE #CandidateS                                  
  DROP TABLE #FinalCandidateList                                  
                                     
    END                                  
   END TRY                                  
   BEGIN CATCH                                  
 --select 'Error found'                                  
     IF OBJECT_ID('tempdb..#Candidate') IS NOT NULL                                  
      BEGIN                                  
       DROP TABLE #Candidate                                  
      END                                  
     IF OBJECT_ID('tempdb..#CandidateS') IS NOT NULL                                  
      BEGIN                                  
       DROP TABLE #CandidateS                                  
      END                                  
     IF OBJECT_ID('tempdb..#FinalCandidateList') IS NOT NULL                                  
      BEGIN                            
       DROP TABLE #FinalCandidateList                                  
 END                                  
    EXEC uspErrorHandling                             
      --UPDATE SearchQueryLog WITH(UPDLOCK)                                 
      --SET ComplationDate = Getdate()                                   
      --Where SearchQueryLog.SearchQueryLogId in (Select SearchQueryLogId FROM @SearchQueryLogIdVal);                                   
   END CATCH;                                  
  END

GO

