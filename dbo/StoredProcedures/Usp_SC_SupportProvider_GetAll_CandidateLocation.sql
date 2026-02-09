    
        
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_CandidateLocation]             
---- =============================================             
---- Author:  Shilpa Kulkarni             
---- Create date: 12-Aug-2024            
---- Description: Get all location with count for candidate             
---- EXEC Usp_SC_SupportProvider_GetAll_CandidateLocation 3,1, null,null,null,null, 59          
---- =============================================          
----Change History ----------------------------------------------------------------------------        
----SrNo.   Changed by    Changed Date    Desc.        
----1    Sunil Jadhav.   17-June-2025   Add Condition for filtering City and States with nulleble condition    
--- 2 Suchit   28.12.205  City added  
---- =============================================                    
@SupportProviderID AS INT = 0,             
@CountryID INT = 1,             
@FreeTextSearch  VARCHAR(200) = NULL,             
@CityIDs AS VARCHAR(2000) = NULL,             
@StateNames AS VARCHAR(2000) = '',             
@ZipcodeNames AS VARCHAR(2000) = NULL,      
@UserID INT=0      
AS             
BEGIN  
             
 BEGIN TRY  
SET NOCOUNT ON;  
             
         DECLARE @Cnt int=1  
             
 DECLARE  @RoleID as INT  
            
    DECLARE @AdminRoleID INT,@NationWideRoleID INT  
  
SELECT  
 @RoleID = RoleID  
FROM UserMaster WITH (NOLOCK)  
WHERE UserID = @UserID;  
SELECT  
 @AdminRoleID = Keyvalue  
FROM APPCONFIG WITH (NOLOCK)  
WHERE Keytext = 'SupportProviderRole.Administrator'  
SELECT  
 @NationWideRoleID = Keyvalue  
FROM APPCONFIG WITH (NOLOCK)  
WHERE Keytext = 'SupportProviderRole.DivisionManager'  
  
CREATE TABLE #CandidateMain (  
 CandidateID INT  
);  
CREATE TABLE #Candidates (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesCity (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesState (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesZipcode (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesZipcodeMiles (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesCountry (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesRestrictedToClients (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesSkills (  
 CandidateID INT  
)  
CREATE TABLE #CandidatesAssign (  
 CandidateID INT  
)  
CREATE TABLE #CandidateFreeTextSearch (  
 CandidateID INT  
)  
CREATE TABLE #FinalCandidateSearch (  
 CandidateID INT  
   ,RowNum INT  
);  
  
          
IF (@RoleID = @AdminRoleID  
 OR @RoleID = @NationWideRoleID)  
BEGIN  
INSERT INTO #CandidateMain  
 SELECT  
  CandidateID  
 FROM vw_SC_SupportProviderCandidate Cand WITH (NOLOCK)  
 WHERE Cand.SupportProviderID = @SupportProviderID  
END  
ELSE  
BEGIN  
INSERT INTO #CandidateMain  
 SELECT DISTINCT  
  CCM.CandidateID  
 FROM vw_SC_SupportProviderCandidate CCM WITH (NOLOCK)  
 INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)  
  ON CCT.CandidateID = CCM.CandidateID  
 INNER JOIN Beta_vw_Candidate_Address CC  
  ON cc.AddressID = CCT.AddressID  
 WHERE CCM.SupportProviderID = @SupportProviderID  
 AND CC.stateid IN (SELECT  
   data  
  FROM dbo.Split(@StateNames, ','))  
END  
  
IF @FreeTextSearch != '""'  
BEGIN  
SET @Cnt = @Cnt + 1  
INSERT INTO #CandidateFreeTextSearch (CandidateID)  
 SELECT DISTINCT  
  CBD.CandidateID  
 FROM #CandidateMain cand  
 INNER JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK)  
  ON CBD.CandidateID = Cand.CandidateID  
   AND EXISTS (SELECT  
     value  
    FROM STRING_SPLIT(@FreeTextSearch, ',')  
    WHERE dbo.UDF_SC_TrimX(value) <> ''  
    AND (cbd.candidatename LIKE '%' + value + '%'))  
END  
ELSE  
BEGIN  
INSERT INTO #CandidateFreeTextSearch (CandidateID)  
 SELECT DISTINCT  
  CandidateID  
 FROM #CandidateMain cand  
END  
  
  
  
IF @CountryID IS NOT NULL  
 AND @CountryID > 0  
BEGIN  
SET @Cnt = @Cnt + 1  
INSERT INTO #CandidatesCountry  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #CandidateMain Cand WITH (NOLOCK)  
 INNER JOIN CandidateMaster CM WITH (NOLOCK)  
  ON CM.CandidateID = cand.CandidateID  
 WHERE CM.CountryID = @CountryID  
END  
ELSE  
BEGIN  
INSERT INTO #CandidatesCountry  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #CandidateMain Cand  
END  
  
IF @CityIDs IS NOT NULL  
 AND @CityIDs IS NOT NULL  
BEGIN  
SET @Cnt = @Cnt + 1  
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
INSERT INTO #CandidatesCity  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #CandidateMain Cand  
END  
  
IF @StateNames IS NOT NULL  
 AND @StateNames <> ''  
BEGIN  
  
SET @Cnt = @Cnt + 1  
INSERT INTO #CandidatesState  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #Candidatemain Cand WITH (NOLOCK)  
 INNER JOIN vw_SC_Candidate_Address CA  
  ON CA.CandidateID = Cand.CandidateID  
 WHERE CA.StateID IN (SELECT  
   Data  
  FROM dbo.Udf_SC_Split(@StateNames, ','))  
  
  
END  
ELSE  
BEGIN  
INSERT INTO #CandidatesState  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #Candidatemain Cand WITH (NOLOCK)  
END  
  
IF @ZipcodeNames IS NOT NULL  
 AND @ZipcodeNames IS NOT NULL  
BEGIN  
SET @Cnt = @Cnt + 1  
INSERT INTO #CandidatesZipcode (CandidateID)  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #Candidatemain Cand WITH (NOLOCK)  
 INNER JOIN vw_SC_Candidate_Address CA  
  ON CA.CandidateID = Cand.CandidateID  
 WHERE CA.ZIPCodeID IN (SELECT  
   Data  
  FROM dbo.Udf_SC_Split(@ZipcodeNames, ','))  
  
END  
ELSE  
BEGIN  
INSERT INTO #CandidatesZipcode (CandidateID)  
 SELECT DISTINCT  
  Cand.CandidateID  
 FROM #Candidatemain Cand WITH (NOLOCK)  
END  
  
  
  
INSERT INTO #FinalCandidateSearch (CandidateID)  
 SELECT  
  main.CandidateID  
 FROM #CandidateMain main  
 INNER JOIN #CandidatesCity cc  
  ON cc.CandidateID = main.CandidateID  
 INNER JOIN #CandidatesState cs  
  ON cs.CandidateID = main.CandidateID  
 INNER JOIN #CandidatesZipcode cz  
  ON cz.CandidateID = main.CandidateID  
 INNER JOIN #CandidatesCountry ccc  
  ON ccc.CandidateID = main.CandidateID  
 INNER JOIN #CandidateFreeTextSearch ctsc  
  ON ctsc.CandidateID = main.CandidateID  
           
-- Step 1: Create temp table to store results      
CREATE TABLE #LocationWiseCandidateCount (  
 Id INT  
   ,Label NVARCHAR(255)  
   ,IdParent INT  
   ,LabelParent NVARCHAR(255)  
   ,[Count] INT  
);  
  
-- Step 2: Insert location-based counts      
INSERT INTO #LocationWiseCandidateCount (Id, Label, IdParent, LabelParent, [Count])  
 SELECT  
  VCA.CityID AS Id  
    ,ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '') AS Label  
    ,VCA.StateID AS IdParent  
    ,ISNULL(VCA.StateName, '') AS LabelParent  
    ,COUNT(VCA.CandidateID) AS [Count]  
 FROM vw_SC_Candidate_Address VCA  
 INNER JOIN #FinalCandidateSearch AS temp WITH (NOLOCK)  
  ON temp.CandidateID = VCA.CandidateID  
 WHERE VCA.CityID IS NOT NULL  
 GROUP BY VCA.CityID  
   ,ISNULL(VCA.CityName, '') + ', ' + ISNULL(VCA.StateName, '')    
   ,VCA.StateID  
   ,ISNULL(VCA.StateName, '')  
  
  
IF @RoleID = @AdminRoleID  
 AND @StateNames IS NULL  
BEGIN  
INSERT INTO #LocationWiseCandidateCount (Id, Label, IdParent, LabelParent, [Count])  
 SELECT  
  -1 AS id  
    ,'Not specified' Label  
    ,-1 AS IdParent  
    ,'Not specified' LabelParent  
    ,COUNT(0) [Count]  
 FROM #FinalCandidateSearch c  
 LEFT JOIN CandidateContactTxn ctx WITH (NOLOCK)  
  ON ctx.CandidateID = c.CandidateID  
 WHERE ctx.CandidateID IS NULL  
END  
SELECT  
 Id  
   ,Label  
   ,IdParent  
   ,LabelParent  
   ,[Count]  
FROM #LocationWiseCandidateCount  
ORDER BY CASE  
 WHEN Label = 'Not specified' THEN 1  
 ELSE 0  
END, -- Put 'Not specified' last      
[Count] DESC;  
  
   
  
DROP TABLE #CandidateMain  
DROP TABLE #Candidates  
DROP TABLE #CandidatesCity  
DROP TABLE #CandidatesState  
DROP TABLE #CandidatesZipcode  
DROP TABLE #CandidatesZipcodeMiles  
DROP TABLE #CandidatesCountry  
DROP TABLE #CandidatesRestrictedToClients  
DROP TABLE #CandidatesSkills  
DROP TABLE #CandidatesAssign  
DROP TABLE #CandidateFreeTextSearch  
DROP TABLE #FinalCandidateSearch;  
DROP TABLE #LocationWiseCandidateCount  
SET NOCOUNT OFF;  
             
 END TRY             
 BEGIN CATCH  
EXEC uspErrorHandling;  
END CATCH;  
END

GO

