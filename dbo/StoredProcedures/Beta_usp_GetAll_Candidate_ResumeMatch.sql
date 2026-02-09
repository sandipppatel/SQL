CREATE PROCEDURE [Beta_usp_GetAll_Candidate_ResumeMatch]  
--=================================================================  
-- Author : Haresh Kyada  
-- Create date : 24-10-2019  
-- Description : GetAll Candidate ResumeMatch   
/*  
-- Change History  
--Sr.No  Updated date  Updated By                  Description   
-- 1.  20/Jul/2023   Kunal                   Get only Old record value from Experience Table. Duplicate Records was showing in Candidate list.   
-- 2.  10/Aug/2023   Sandip Patel.                 If Requirement has remote location, then also showing the candidates list for assessment.  
-- 4.       18-oct-2023         Sunil Jadhav                    Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team   
*/  
--=================================================================  
--DECLARE  
 @PageNo INT= 1  
,@PageSize INT= 20   
,@RequirementID INT= 0  
,@CompanyID TINYINT= 1  
,@OrderBy VARCHAR(50) = 'Score'  
,@SortBy VARCHAR(5)  = 'DESC'  
AS  
BEGIN  
 BEGIN TRY  
  -- SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;  
  DECLARE @FirstRec INT  
  SELECT @FirstRec = (@PageNo - 1) * @PageSize  
    
  DECLARE @OLat FLOAT,@OLong FLOAT,@IsRemote BIT, @StartLatitude FLOAT, @StartLongitude FLOAT   
  ,@ZipCode Varchar(20)  
     
  
  SELECT @OLat=zm.Latitude  
   ,@OLong=zm.Longitude ,@IsRemote=ISNULL(rm.IsRemoteLocation,0)  
   ,@ZipCode=ZM.ZipCode   
   FROM RequirementMaster rm WITH(NOLOCK)  
   INNER JOIN RequirementLocation RL WITH (NOLOCK)   
    ON RL.RequirementID = RM.RequirementID  
   INNER JOIN AddressMaster AM WITH (NOLOCK)   
    ON am.AddressID=RL.AddressID  
   INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK)   
    ON AM.ZIPCodeID=ZM.ZIPCodeID  
   WHERE rm.RequirementID=@RequirementID  
  
   DECLARE @GEO1 GEOGRAPHY  
  
   --Delete Temp if Exists  
   IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL  
    BEGIN  
     DROP TABLE #tmpZip  
    END   
     
   CREATE TABLE #tmpZip (ZIPCodeID INT,Miles DECIMAL)  
    
  
  
   SELECT @StartLatitude = Latitude,@StartLongitude = Longitude  
      FROM Zipcodemaster WITH (NOLOCK)  
      WHERE ZipCode = @ZipCode  
         
  
  
   IF  ((@StartLatitude IS NOT NULL OR @StartLatitude <>0 ) AND  (@StartLongitude IS NOT NULL OR @StartLongitude <>0))  
   BEGIN           
     SET @geo1= GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326)  
       
     INSERT INTO #tmpZip(ZIPCodeID,Miles)  
     SELECT ZIPCodeID  
         ,ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(Latitude,0),ISNULL(Longitude,0), 4326)))/ 1609.344, 2) AS Miles    
     FROM ZIPCodeMaster  WITH(NOLOCK)   
      WHERE CompanyID=@CompanyID  
      
   END   
  
  
;WITH CTE AS (
    SELECT  
        CM.CandidateID,
        ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), ISNULL(Email, 'cm')) AS CandidateName,
        AM.ZIPCode,
        AM.MainAddress,
        CM.Email,
        CM.Home,
        CM.Mobile,
        CM.Work,
        CM.CreatedDate,
        cand.SubmissionHistory,
        FLAGS.IsHotListed,
        FLAGS.IsDNC,
        CM.VerifiedByEmail,
        CM.ProfileUpdatedOn,
        CJT.JobTypes AS JobType,
        CM.Relocation,
        VM.VisaName,
		COUNT(*) OVER () AS TotalCount,
        TotalYears = (
            SELECT TOP 1 TotalYears 
            FROM ResumeExperiences RE WITH (NOLOCK)
            LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID
            WHERE RE.ResumeID = CR.ResumeID 
            ORDER BY ExperienceDetailID ASC
        ),
        CS.MinSalary,
        CS.MaxSalary,
        CandidateSkills = STUFF((
            SELECT ', ' + SM.SkillName
            FROM SkillMaster SM WITH (NOLOCK)
            INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID
            INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID = SDPL.SkillDetailID
            INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID
            INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID
            WHERE CR.CandidateID = CM.CandidateID
            ORDER BY SDPL.PriorityLevel DESC
            FOR XML PATH('')
        ), 1, 1, ''),
        PreferredCity = STUFF((
            SELECT ', ' + RCityM.CityName
            FROM CandidateRelocation CRL WITH (NOLOCK)
            LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID
            WHERE CRL.CandidateID = CM.CandidateID
            FOR XML PATH ('')
        ), 1, 2, ''),
        PreferredState = STUFF((
            SELECT ', ' + RSM.StateName
            FROM CandidateRelocation CRL WITH (NOLOCK)
            LEFT JOIN StateMaster RSM WITH (NOLOCK) ON RSM.StateID = CRL.StateID
            WHERE CRL.CandidateID = CM.CandidateID
            FOR XML PATH ('')
        ), 1, 2, ''),
        Rmatch.Score,
        zip1.Miles,
        CandidateLoc = CONCAT(AM.Latitude, ',', AM.Longitude),
        RequirementLoc = CONCAT(@OLat, ',', @OLong)
    FROM CandidateMaster CM WITH (NOLOCK)
    LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID
    LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID
    LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID
    LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID
    LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID
    LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID = CM.CandidateID
    LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID
    LEFT JOIN #tmpZip zip1 ON zip1.ZIPCodeID = AM.ZIPCodeID
    LEFT OUTER JOIN (
        SELECT s.CandidateID, COUNT(1) AS SubmissionHistory
        FROM Selection S WITH (NOLOCK)
        INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID
        WHERE ms.ActionTaken >= 3
        GROUP BY s.CandidateID
    ) AS cand ON cand.CandidateID = CM.CandidateID
    LEFT JOIN (
        SELECT CandidateID,
            SUM(CASE WHEN cfg.FlagID = 5 THEN 1 ELSE 0 END) AS IsHotListed,
            SUM(CASE WHEN cfg.FlagID = 14 THEN 1 ELSE 0 END) AS IsDNC
        FROM CandidateFlag cfg WITH (NOLOCK)
        WHERE cfg.FlagID IN (5, 14)
        GROUP BY cfg.CandidateID
    ) FLAGS ON FLAGS.CandidateID = CM.CandidateID
    INNER JOIN ResumeMatch Rmatch WITH (NOLOCK) ON Rmatch.CandidateID = CM.CandidateID
    WHERE Rmatch.RequirementID = @RequirementID
)
SELECT 
    *  -- This will give the total count of rows for pagination
FROM CTE
ORDER BY
    CASE WHEN @OrderBy = 'Email' AND @SortBy = 'ASC' THEN Email END ASC,
    CASE WHEN @OrderBy = 'Email' AND @SortBy = 'DESC' THEN Email END DESC,
    CASE WHEN @OrderBy = 'FirstName' AND @SortBy = 'ASC' THEN CandidateName END ASC,
    CASE WHEN @OrderBy = 'FirstName' AND @SortBy = 'DESC' THEN CandidateName END DESC,
    CASE WHEN @OrderBy = 'CandidateID' AND @SortBy = 'ASC' THEN CandidateID END ASC,
    CASE WHEN @OrderBy = 'CandidateID' AND @SortBy = 'DESC' THEN CandidateID END DESC,
    CASE WHEN @OrderBy = 'ProfileUpdatedOn' AND @SortBy = 'ASC' THEN ProfileUpdatedOn END ASC,
    CASE WHEN @OrderBy = 'ProfileUpdatedOn' AND @SortBy = 'DESC' THEN ProfileUpdatedOn END DESC,
    CASE WHEN @OrderBy = 'Miles' AND @SortBy = 'ASC' THEN Miles END ASC,
    CASE WHEN @OrderBy = 'Miles' AND @SortBy = 'DESC' THEN Miles END DESC,
    CASE WHEN @OrderBy = 'Score' AND @SortBy = 'ASC' THEN Score END ASC,
    CASE WHEN @OrderBy = 'Score' AND @SortBy = 'DESC' THEN Score END DESC
OFFSET @FirstRec ROWS
FETCH NEXT @PageSize ROWS ONLY
OPTION (RECOMPILE);
     
   SET NOCOUNT OFF;  
 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling  
 END CATCH;  
END

GO

