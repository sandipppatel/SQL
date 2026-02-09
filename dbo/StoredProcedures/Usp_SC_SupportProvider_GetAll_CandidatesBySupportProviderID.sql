  
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_CandidatesBySupportProviderID]                                         
-- =============================================                                         
-- Author  : Shilpa Kulkarni                                        
-- Create date : 12-Aug-2024                                         
-- Description : Get all Candidate details by Sp ID                                     
                              
-- =============================================                                      
-- Change History                                                                                              
-- ---------------------------------------------------------------------------------                          
-- SrNo.   Changed By     Changed Date    Description                                                          
-- ---------------------------------------------------------------------------------                          
-- 1       Sunil Jadhav   16-June-2025    Add condition for filtering City and State with nullable condition                          
-- 2       Haresh Kyada   06-Aug-2025     Added sorting by FirstName, ProfileUpdateDate, and RegisterDate               
-- 3       Suchit Khunt   28.12.2025      Dates & ReferralType filter added          
-- 4       Sandip Patel   05-01-2026      Add Logic for Referral, Self-Registered and Unregistered-Referrals in Condition     
-- 5       Shilpa Kulkarni 23-01-2026   Removed vw_SC_SupportProviderCandidate_WithInEligible view from logic as NA in TalentArbor
-- ---------------------------------------------------------------------------------                          
/* EXEC Usp_SC_SupportProvider_GetAll_CandidatesBySupportProviderID                            
     @PageNo = 1,                            
     @PageSize = 100,                            
     @OrderBy = 'ProfileUpdatedOn',                            
     @SortBy = 'ASC',                            
     @SupportProviderID = 3,                            
     @CityIDs = null, -- example: comma-separated list like '17,10144'                            
     @Skills = null, -- example skills                            
     @Experience = null,                            
     @Miles = null,                            
     @ZipCode = null,                            
     @FreeTextSearch = 'amitkumar+1016dec@rangam.com',                            
     @UserID = 59,                            
     @StateNames =null, -- example state IDs                            
     @ZipcodeNames = NULL,                            
     @CountryID = 1,                            
     @RestrictedToClients = NULL,                            
     @AssignedCandidates = null,                            
     @DisconnectedCandidates = NULL,          
     @CandidateProgramStatusMasterIDs = '2';                            
  */                            
-- =============================================                                      
-- DECLARE                                     
@PageNo AS INT = 1,                                    
@PageSize AS INT = 10,                                    
@OrderBy AS VARCHAR(250) = 'Date',                                    
@SortBy AS VARCHAR(10) = 'DESC',                                    
@SupportProviderID AS INT = 3673,                                    
@CityIDs AS VARCHAR(2000) = NULL,                                  
@Skills AS VARCHAR(2000) = NULL,                                    
@Experience AS INT = 0,                                    
@Miles AS INT = 0,                                    
@ZipCode AS VARCHAR(10) = NULL,                                    
@FreeTextSearch AS VARCHAR(200) = NULL,                                    
@UserID INT = 12650,                                    
@StateNames AS VARCHAR(2000) =NULL,                                   
@ZipcodeNames AS VARCHAR(2000) = NULL,                                    
@CountryID AS INT = 0,                                    
@RestrictedToClients AS VARCHAR(250) = NULL,                                    
@AssignedCandidates AS VARCHAR(10) = NULL,                                    
@DisconnectedCandidates AS VARCHAR(10) = NULL,              
@DateRangeFromDate AS DateTime = NULL,              
@DateRangeToDate AS DateTime = NULL,              
@CandidateProgramStatusMasterIDs AS VARCHAR(100) = '',            
@ReferralType AS VARCHAR(500) = ''            
AS                                         
BEGIN                                                 
 BEGIN TRY              
SET NOCOUNT ON;              
                                         
                   
 DECLARE @HighLatitude FLOAT;              
                                         
 DECLARE @LowLatitude FLOAT;              
                                         
 DECLARE @HighLongitude FLOAT;              
                                         
 DECLARE @LowLongitude FLOAT;              
                                         
 DECLARE @StartLatitude FLOAT;              
                                         
 DECLARE @StartLongitude FLOAT;              
                                         
 DECLARE @LatitudeRange FLOAT;              
                                         
 DECLARE @LongitudeRange FLOAT;                                           
                                       
 CREATE TABLE #CandidateMain(CandidateID INT);              
                                     
 CREATE TABLE #Candidates(CandidateID INT)              
                              
 CREATE TABLE #CandidatesCity(CandidateID INT)              
                    
 CREATE TABLE #CandidatesState(CandidateID INT)              
                              
 CREATE TABLE #CandidatesZipcode(CandidateID INT)              
                              
 CREATE TABLE #CandidatesZipcodeMiles(CandidateID INT)              
                              
 CREATE TABLE #CandidatesCountry(CandidateID INT)              
                              
 CREATE TABLE #CandidatesRestrictedToClients(CandidateID INT)              
                              
 CREATE TABLE #CandidatesSkills(CandidateID INT)              
                             
 CREATE TABLE #CandidatesAssign(CandidateID INT)              
                             
 CREATE TABLE #CandidateFreeTextSearch(CandidateID INT)              
                            
 CREATE TABLE #FinalCandidateSearch(CandidateID INT,RowNum INT);              
                                     
                               
 DECLARE  @RoleID as INT              
                              
    DECLARE @AdminRoleID INT,@NationWideRoleID INT              
              
SELECT              
 @RoleID = RoleID              
FROM UserMaster WITH (NOLOCK)              
WHERE UserID = @UserID;              
              
DECLARE @Cnt INT = 1              
IF @SupportProviderID > 0              
BEGIN              
SELECT              
 @AdminRoleID = Keyvalue              
FROM APPCONFIG WITH (NOLOCK)              
WHERE Keytext = 'SupportProviderRole.Administrator'              
SELECT              
 @NationWideRoleID = Keyvalue              
FROM APPCONFIG WITH (NOLOCK)              
WHERE Keytext = 'SupportProviderRole.DivisionManager'              
              
IF (@RoleID = @AdminRoleID              
 OR @RoleID = @NationWideRoleID)              
BEGIN              
INSERT INTO #CandidateMain              
 --SELECT              
 -- CandidateID              
 --FROM vw_SC_SupportProviderCandidate_WithInEligible Cand WITH (NOLOCK)              
 --WHERE Cand.SupportProviderID = @SupportProviderID  
 SELECT distinct C.CandidateID       
     FROM vw_SC_CandidateBasicDetail C WITH (NOLOCK)        
     INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)        
    ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1       
     INNER JOIN SupportProviderCandidateAssignTxn AT WITH (NOLOCK)        
       ON AT.CandidateID =C.CandidateID  and At.UserID = @UserID        
           WHERE CCM.SupportProviderID = @SupportProviderID        
    -- AND At.UserID = @UserID
END              
ELSE              
BEGIN              
IF (@StateNames IS NULL)              
BEGIN              
SELECT              
 @StateNames = STRING_AGG(SM.StateName, ', ')              
FROM UserStateTxn UST WITH (NOLOCK)              
LEFT JOIN StateMaster SM WITH (NOLOCK)              
 ON SM.StateID = UST.StateID              
WHERE UST.UserID = @UserID              
END    
INSERT INTO #CandidateMain              
 --SELECT DISTINCT              
 -- CCM.CandidateID              
 --FROM vw_SC_SupportProviderCandidate_WithInEligible CCM WITH (NOLOCK)              
 --INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)              
 -- ON CCT.CandidateID = CCM.CandidateID              
 --INNER JOIN Beta_vw_Candidate_Address CC              
 -- ON cc.AddressID = CCT.AddressID              
 --WHERE CCM.SupportProviderID = @SupportProviderID     
 SELECT distinct C.CandidateID       
     FROM vw_SC_CandidateBasicDetail C WITH (NOLOCK)        
     INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)        
    ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1       
     INNER JOIN SupportProviderCandidateAssignTxn AT WITH (NOLOCK)        
       ON AT.CandidateID =C.CandidateID  and At.UserID = @UserID        
           WHERE CCM.SupportProviderID = @SupportProviderID        
     AND At.UserID = @UserID
 AND C.stateid IN (SELECT              
   data              
  FROM dbo.Split(@StateNames, ','))              
END              
IF (@CityIDs = '')              
BEGIN              
SET @CityIDs = NULL              
                            
    END              
                            
   IF(@Skills = '')                            
    BEGIN              
SET @Skills = NULL              
                            
    END              
                            
   IF(@RestrictedToClients = '')                            
    BEGIN              
SET @RestrictedToClients = NULL              
                            
    END              
                            
   IF(@StateNames = '')                            
    BEGIN              
SET @StateNames = NULL              
                  
    END              
                            
                            
   IF @CityIDs IS NOT NULL                            
    BEGIN              
                       
  IF EXISTS (SELECT              
  1              
 FROM dbo.Udf_SC_Split(@CityIDs, ',')              
 WHERE data = '-1')              
BEGIN              
INSERT INTO #CandidatesCity              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 LEFT JOIN CandidateContactTxn ctx WITH (NOLOCK)              
  ON ctx.CandidateID = Cand.CandidateID              
 WHERE ctx.CandidateID IS NULL              
END              
              
              
INSERT INTO #CandidatesCity              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 INNER JOIN vw_SC_Candidate_Address CA              
  ON CA.CandidateID = Cand.CandidateID              
 WHERE (CA.CityID IN (SELECT              
   data              
  FROM dbo.Udf_SC_Split(@CityIDs, ','))              
 )              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesCity (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @Skills IS NOT NULL              
BEGIN              
INSERT INTO #CandidatesSkills              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain cand              
 INNER JOIN CandidateResume CR WITH (NOLOCK)              
  ON Cand.CandidateID = CR.CandidateID              
 INNER JOIN ResumeSkills RS WITH (NOLOCK)              
  ON CR.ResumeID = RS.ResumeID              
 LEFT JOIN SkillDetail SD WITH (NOLOCK)              
  ON RS.SkillsID = SD.SkillsID              
 LEFT JOIN SkillMaster SM WITH (NOLOCK)              
  ON SD.SkillID = SM.SkillID              
 WHERE SM.SkillName IN (SELECT              
   data              
  FROM dbo.Udf_SC_Split(@Skills, ','))              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesSkills (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @RestrictedToClients IS NOT NULL              
BEGIN              
INSERT INTO #CandidatesRestrictedToClients              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain cand              
 INNER JOIN CandidateMaster CAN WITH (NOLOCK)              
  ON Cand.CandidateID = CAN.CandidateID              
 WHERE CAN.ClientID IN (SELECT              
   data              
  FROM dbo.Udf_SC_Split(@RestrictedToClients, ','))              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesRestrictedToClients (CandidateID)        
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @AssignedCandidates IS NOT NULL              
 AND @AssignedCandidates <> ''              
 AND @DisconnectedCandidates IS NULL              
BEGIN              
INSERT INTO #CandidatesAssign              
 SELECT distinct C.CandidateID       
     FROM vw_SC_CandidateBasicDetail C WITH (NOLOCK)        
     INNER JOIN SupportProviderCandidateConnection CCM WITH (NOLOCK)        
    ON C.CandidateID = CCM.CandidateID and CCM.IsActive = 1       
     INNER JOIN SupportProviderCandidateAssignTxn AT WITH (NOLOCK)        
       ON AT.CandidateID =C.CandidateID  and At.UserID = @UserID        
           WHERE CCM.SupportProviderID = @SupportProviderID        
     AND At.UserID = @UserID         
 AND @AssignedCandidates = 'Y'              
 --AND CCM.SupportProviderID = @SupportProviderID              
 AND AT.IsCandidateAssignActive = 1              
 --AND CATxn.UserID = @UserID              
              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesAssign (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
IF @FreeTextSearch != '""'              
 AND @FreeTextSearch IS NOT NULL              
BEGIN              
              
INSERT INTO #CandidateFreeTextSearch              
 SELECT DISTINCT              
  CBD.CandidateID              
 FROM #CandidateMain cand              
 INNER JOIN vw_SC_Candidate_Address CA              
  ON CA.CandidateID = Cand.CandidateID              
 INNER JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK)              
  ON CBD.CandidateID = Cand.CandidateID              
   AND EXISTS (SELECT              
     value              
    FROM STRING_SPLIT(@FreeTextSearch, ',')              
    WHERE dbo.UDF_SC_TrimX(value) <> ''              
    AND ((cbd.candidatename LIKE '%' + value + '%') OR (cbd.email LIKE '%' + value + '%')))              
END              
ELSE              
BEGIN              
INSERT INTO #CandidateFreeTextSearch (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
              
END              
              
IF @StateNames IS NOT NULL              
BEGIN              
INSERT INTO #CandidatesState              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 INNER JOIN vw_SC_Candidate_Address CA              
  ON CA.CandidateID = Cand.CandidateID              
 WHERE CA.StateID IN (SELECT              
   Data              
  FROM dbo.Udf_SC_Split(@StateNames, ','))              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesState (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @ZipcodeNames IS NOT NULL              
 AND @ZipcodeNames IS NOT NULL              
BEGIN              
INSERT INTO #CandidatesZipcode (CandidateID)              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 INNER JOIN vw_SC_Candidate_Address CA              
  ON CA.CandidateID = Cand.CandidateID              
 WHERE CA.ZIPCodeID IN (SELECT              
   Data              
  FROM dbo.Udf_SC_Split(@ZipcodeNames, ','))              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesZipcode (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @CountryID IS NOT NULL              
BEGIN              
INSERT INTO #CandidatesCountry              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 LEFT JOIN CandidateMaster CM WITH (NOLOCK)              
  ON CM.CandidateID = cand.CandidateID              
 WHERE CM.CountryID = 1              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesCountry (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
              
IF @Miles IS NOT NULL              
 AND @Miles <> 0              
 AND @ZipCode IS NOT NULL              
 AND @ZipCode <> ''              
BEGIN              
SELECT              
 @StartLatitude = Latitude              
   ,@StartLongitude = Longitude              
FROM Zipcodemaster WITH (NOLOCK)              
WHERE ZipCode = @ZipCode;              
              
SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);              
SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;              
SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);              
SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;              
SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));              
SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;              
              
INSERT INTO #CandidatesZipcodeMiles (CandidateID)              
 SELECT DISTINCT              
  Cand.CandidateID              
 FROM #CandidateMain Cand WITH (NOLOCK)              
 INNER JOIN vw_SC_CandidateBasicDetail VCD WITH (NOLOCK)              
  ON VCD.CandidateID = Cand.CandidateID              
 WHERE (VCD.Longitude BETWEEN @LowLongitude AND @HighLongitude              
 AND VCD.Latitude BETWEEN @LowLatitude AND @HighLatitude)              
END              
ELSE              
BEGIN              
INSERT INTO #CandidatesZipcodeMiles (CandidateID)              
 SELECT              
  CandidateID              
 FROM #CandidateMain              
END              
                        
INSERT INTO #FinalCandidateSearch (CandidateID)              
 SELECT              
  main.CandidateID              
 FROM #CandidateMain main              
 Left JOIN #CandidatesCity cc              
  ON cc.CandidateID = main.CandidateID              
 Left JOIN #CandidatesState cs              
  ON cs.CandidateID = main.CandidateID              
 Left JOIN #CandidatesZipcode cz              
  ON cz.CandidateID = main.CandidateID              
 Left JOIN #CandidatesZipcodeMiles czm              
  ON czm.CandidateID = main.CandidateID              
 Left JOIN #CandidatesCountry ccc              
  ON ccc.CandidateID = main.CandidateID              
 Left JOIN #CandidatesRestrictedToClients crc              
  ON crc.CandidateID = main.CandidateID              
 Left JOIN #CandidatesSkills csc              
  ON csc.CandidateID = main.CandidateID              
 Left JOIN #CandidatesAssign caac              
  ON caac.CandidateID = main.CandidateID              
 Left JOIN #CandidateFreeTextSearch ctsc              
  ON ctsc.CandidateID = main.CandidateID              
IF @PageSize = 0              
BEGIN              
SELECT              
 @PageSize = COUNT(0)              
FROM #FinalCandidateSearch              
END              
DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;              
            
  DROP TABLE IF EXISTS #LoginCandList          
  CREATE TAble #LoginCandList (CID INT)          
          
  INSERT INTO #LoginCandList ( CID )          
  SELECT CM.CandidateID            
              
   FROM #FinalCandidateSearch CM            
   Left JOIN CandidateLoginTxn TXN WITH (NOLOCK) ON CM.CandidateID = TXN.CandidateID            
   WHERE TXN.LoginStatus = 'Success' AND TXN.CandidateID > 0            
   UNION            
   SELECT CM.CandidateID            
                
   FROM #FinalCandidateSearch CM            
   INNER JOIN CandidateMaster Cand WITH (NOLOCK) ON  CM.CandidateID = cand.CandidateID            
   Left JOIN EmailToCandidate ETC WITH (NOLOCK) ON LOWER(Cand.Email) = LOWER(ETC.EmailTo)            
   WHERE EmailSubject = 'Welcome to RangamWorks!'            
   GROUP BY CM.CandidateID            
          
          
SELECT              
 CBD.CandidateID              
   --,cps.CandidateProgramStatusMasterID              
   ,CBD.FirstName              
   ,CBD.LastName              
   ,ISNULL(CBD.FirstName, '') + ' ' + ISNULL(CBD.LastName, '') AS CandidateName              
   ,CBD.Email AS Email              
   ,CBD.Mobile AS PhoneNumber              
   ,CBD.City              
   ,CBD.State              
   ,CBD.ZipCode              
   ,CM.ClientID              
   ,CMA.ClientName              
   ,CM.OtherClientJobRestrictTime              
   ,CM.CountryID              
   ,JobTitleText = (SELECT              
   STUFF((SELECT              
     ',' + LTRIM(RTRIM(JM.JobTitleText))              
    FROM CandidateDesiredJobTitleTxn CDJT WITH (NOLOCK)              
    LEFT JOIN JobTitleMaster JM WITH (NOLOCK)              
     ON JM.JobTitleID = CDJT.JobTitleID              
    WHERE CDJT.CandidateID = FS.CandidateID              
    FOR XML PATH (''))              
   , 1, 1, ''))              
   ,CBD.CreatedDate              
   ,resumes.ResumeID AS ResumeId              
   ,COUNT(0) OVER () AS TotalCount              
   ,AssignedMembers = (SELECT              
   STUFF((SELECT              
     ',' + LTRIM(RTRIM(UM.DisplayUserName))              
    FROM SupportProviderCandidateAssignTxn CAT WITH (NOLOCK)              
    LEFT JOIN UserMaster UM WITH (NOLOCK)              
     ON UM.UserID = CAT.UserID              
    WHERE CAT.SupportProviderID = @SupportProviderID              
    AND UM.SupportProviderID = @SupportProviderID              
    AND CAT.CandidateID = FS.CandidateID              
    FOR XML PATH (''))              
   , 1, 1, ''))              
FROM #FinalCandidateSearch FS              
LEFT JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK)              
 ON CBD.CandidateID = FS.CandidateID              
LEFT JOIN CandidateMaster CM WITH (NOLOCK)              
 ON CBD.CandidateID = CM.CandidateID              
LEFT JOIN (SELECT              
  ResumeID              
    ,CandidateID              
    ,ROW_NUMBER() OVER (PARTITION BY CandidateID ORDER BY ResumeID DESC) RowNum              
 FROM SubmissionResume SR WITH (NOLOCK)) resumes              
 ON resumes.CandidateID = FS.CandidateID              
  AND resumes.RowNum = 1              
LEFT OUTER JOIN ClientMaster CMA WITH (NOLOCK)              
 ON CMA.ClientID = CM.ClientID              
--OUTER APPLY (SELECT TOP 1              
--  *              
-- FROM CandidateProgramStatusTxn cps              
-- WHERE cps.CandidateID = CM.CandidateID              
-- ORDER BY cps.CreatedDate DESC) cps              
--WHERE                
--(              
--      cps.CandidateProgramStatusMasterID IN (              
--        SELECT CAST(value AS INT)              
--        FROM STRING_SPLIT(@CandidateProgramStatusMasterIDs, ',')              
--    )              
    --OR (              
    --    cps.CandidateProgramStatusMasterID IS NULL              
    --    AND EXISTS (              
    --        SELECT 1              
    --        FROM STRING_SPLIT(@CandidateProgramStatusMasterIDs, ',')              
    --        WHERE TRY_CAST(value AS INT) = 3              
    --    )              
    --)              
--)              
WHERE (@DateRangeFromDate IS NULL              
OR CM.CreatedDate >= CAST(@DateRangeFromDate AS DATE))              
AND (@DateRangeToDate IS NULL              
OR CM.CreatedDate < DATEADD(DAY, 1, CAST(@DateRangeToDate AS DATE)))         
        
        
AND        
(        
    -- No filter or All        
    @ReferralType IS NULL        
    OR LTRIM(RTRIM(@ReferralType)) = ''        
    OR EXISTS (        
        SELECT 1        
        FROM STRING_SPLIT(@ReferralType, ',') s        
        WHERE LTRIM(RTRIM(s.value)) = 'All'        
    )        
        
    -- Referral        
    OR (        
        EXISTS (        
            SELECT 1        
            FROM STRING_SPLIT(@ReferralType, ',') s        
            WHERE LTRIM(RTRIM(s.value)) = 'Referral'        
        )        
        AND EXISTS (        
            SELECT 1        
            FROM CandidateReferral CR        
            INNER JOIN #LoginCandList T ON T.CID = CR.CandidateID        
            WHERE CR.CandidateID = CM.CandidateID        
        )        
    )        
        
    -- Referral UnRegistered        
    OR (        
        EXISTS (        
            SELECT 1        
            FROM STRING_SPLIT(@ReferralType, ',') s        
            WHERE LTRIM(RTRIM(s.value)) = 'Referral UnRegistered'        
        )        
        AND EXISTS (        
            SELECT 1        
            FROM CandidateReferral CR        
            LEFT JOIN #LoginCandList T ON T.CID = CR.CandidateID        
            WHERE CR.CandidateID = CM.CandidateID        
              AND T.CID IS NULL        
        )        
    )        
        
    -- Self Registered        
    OR (        
        EXISTS (        
            SELECT 1        
            FROM STRING_SPLIT(@ReferralType, ',') s        
            WHERE LTRIM(RTRIM(s.value)) = 'Self Registered'        
        )        
        AND NOT EXISTS (        
            SELECT 1        
            FROM CandidateReferral CR        
            WHERE CR.CandidateID = CM.CandidateID        
        )        
    )        
)        
        
--AND (            
--    ((@ReferralType IS NULL            
--        OR LTRIM(RTRIM(@ReferralType)) = ''            
--        OR @ReferralType = 'All') and 1 = 1)          
          
--    OR ( @ReferralType = 'Referral'            
--                AND EXISTS (SELECT 1 FROM CandidateReferral CR INNER JOIN #LoginCandList T ON T.CID = CR.CandidateID          
--                            WHERE CR.CandidateID = CM.CandidateID)           
--            )            
          
--    OR (            
--                @ReferralType = 'Referral UnRegistered'            
--                AND EXISTS (SELECT 1 FROM CandidateReferral CR LEFT JOIN #LoginCandList T ON T.CID = CR.CandidateID          
--                            WHERE CR.CandidateID = CM.CandidateID and T.CID is null)          
--            )            
--    OR (            
--                @ReferralType = 'Self Registered'            
--                AND NOT EXISTS (SELECT 1 FROM CandidateReferral CR WHERE CR.CandidateID = CM.CandidateID)            
--            )            
            
--)            
        
        
ORDER BY CASE              
 WHEN @OrderBy = 'Date' AND              
  (@SortBy = 'DESC') THEN CM.ProfileUpdatedOn              
END DESC,              
CASE              
 WHEN @OrderBy = 'Date' AND              
  (@SortBy = 'ASC') THEN CM.ProfileUpdatedOn              
END ASC,              
CASE              
 WHEN @OrderBy = 'ProfileUpdatedOn' AND              
  (@SortBy = 'DESC') THEN CM.ProfileUpdatedOn              
END DESC,              
CASE              
 WHEN @OrderBy = 'ProfileUpdatedOn' AND              
  (@SortBy = 'ASC') THEN CM.ProfileUpdatedOn              
END ASC,              
CASE              
 WHEN @OrderBy = 'CreatedDate' AND              
  (@SortBy = 'DESC') THEN CM.CreatedDate              
END DESC,              
CASE              
 WHEN @OrderBy = 'CreatedDate' AND              
  (@SortBy = 'ASC') THEN CM.CreatedDate              
END ASC,              
CASE              
 WHEN @OrderBy = 'FirstName' AND              
  (@SortBy = 'DESC') THEN CM.FirstName              
END DESC,              
CASE              
 WHEN @OrderBy = 'FirstName' AND              
  (@SortBy = 'ASC') THEN CM.FirstName              
END ASC              
OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY              
OPTION (RECOMPILE);              
END              
              
DROP TABLE if exists #CandidateMain              
DROP TABLE if exists #Candidates              
DROP TABLE if exists #CandidatesCity              
DROP TABLE if exists #CandidatesState              
DROP TABLE if exists #CandidatesZipcode              
DROP TABLE if exists #CandidatesZipcodeMiles              
DROP TABLE if exists #CandidatesCountry              
DROP TABLE if exists #CandidatesRestrictedToClients              
DROP TABLE if exists #CandidatesSkills              
DROP TABLE if exists #CandidatesAssign              
DROP TABLE if exists #CandidateFreeTextSearch              
DROP TABLE if exists #FinalCandidateSearch;              
DROP TABLE if exists #LoginCandList;            
          
SET NOCOUNT OFF;              
                                         
 END TRY                                         
 BEGIN CATCH              
EXEC uspErrorHandling;              
END CATCH;              
END

GO

