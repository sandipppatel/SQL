CREATE PROCEDURE [Beta_usp_GetAll_Candidate_ResumeMatchByAI]    
--========================================================================    
-- Author  : Kruti Tur    
-- Updated On : 10/12/2022    
-- Description : Fetch Basic Details for Candidate...    
-- Parameters : EXEC [dbo].[Beta_usp_GetAll_Candidate_ResumeMatchByAI] @RequirementID = 46191    
/*    
Change History ----------------------------------------------------------------------------    
SrNo.   Changed by    Changed Date    Desc.    
1    Kunal Adhikari   25-July-2023    Get only Old record value from Experience Table. Duplicate Records was showing in Candidate list.     
2    Sandip Patel   24-Aug-2023     Improve SP Performance and Reduce Code for calculating the Miles.    
3    Kruti tur    09-Oct-2023     Added requirementId,candidateid & TotalCountCTE into sp.    
                 Renamed SP name meaning full - OLD SP Name= Beta_usp_GetAll_Candidate_TempResumeMatch, New SP Name= Beta_usp_GetAll_Candidate_ResumeMatchByAI     
4               Sunil Jadhav            18-oct-2023                 Get only top 20 Skills Based on Skill detail Priority Level --Req From AI team     
5    Sandip Patel   22-Feb-2024     Getting Latest Candidate scored in resumematch table. 
6	 Srishti Gaur	14-Nov-2023		Getting error resolve for ambigious column on requirement detail ->getall --CABID:10971
------------------------------------------------------------------------------------------------------    
*/    
--DECLARE     
@PageNo INT= 1    
,@PageSize INT= 20     
,@RequirementID INT= 0    
,@CompanyID TINYINT= 1    
,@OrderBy VARCHAR(50)= 'Miles'    
,@SortBy VARCHAR(5) = 'DESC'    
AS    
BEGIN    
 BEGIN TRY    
  -- SET NOCOUNT ON added to prevent extra result sets from    
  SET NOCOUNT ON;      
  DECLARE @FirstRec INT = 0  , @CounytryID int  = 1    
  SELECT @FirstRec = (@PageNo - 1) * @PageSize    
      
  DECLARE @OLat FLOAT,@OLong FLOAT,@IsRemote BIT, @StartLatitude FLOAT, @StartLongitude FLOAT     
  ,@ZipCode Varchar(20)    
  SELECT @OLat=zm.Latitude    
   ,@OLong=zm.Longitude ,@IsRemote=ISNULL(rm.IsRemoteLocation,0)    
   ,@ZipCode=ZM.ZipCode    
   ,@CounytryID = ISNULL(RM.CountryID,1)    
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
   IF OBJECT_ID('tempdb.dbo.#tmpZip') IS NOT NULL    
    BEGIN    
     DROP TABLE #tmpZip    
    END     
       
   CREATE TABLE #tmpZip (ZIPCodeID INT PRIMARY KEY, Miles DECIMAL, Latitude FLOAT, Longitude FLOAT)    
        
   ;WITH ZipData as (    
    SELECT Zipcode, CityID,Latitude, Longitude    
         FROM Zipcodemaster WITH (NOLOCK)    
         WHERE ZipCode = @ZipCode    
    )    
    Select @StartLatitude = Latitude,@StartLongitude = Longitude FROM ZipData ZM    
    WHERE NOT EXISTS(Select 1 from CityMaster c WITH(NOLOCK) Where C.CityID  = ZM.CityID AND Contains(c.CityName,'Undefined'))    
         
   IF @StartLatitude is not null AND @StartLatitude <> 0     
     BEGIN     
        SET @geo1= CASE WHEN @StartLatitude IS NOT NULL THEN GEOGRAPHY::Point(@StartLatitude, @StartLongitude, 4326) ELSE NULL END    
     END     
          
         
        
    
    ;WITH SPResult as(    
    SELECT CM.CandidateID    
    ,ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName    
    ,FirstName    
    ,AM.ZIPCode    
    ,AM.MainAddress    
    ,CM.Email    
    ,CM.Home    
    ,CM.Mobile        
    ,CM.Work            
    ,CM.CreatedDate    
    ,cand.SubmissionHistory    
    ,FLAGS.IsHotListed    
    ,FLAGS.IsDNC    
    ,CM.VerifiedByEmail    
    ,cm.ProfileUpdatedOn    
    ,CJT.JobTypes AS JobType    
    ,cm.Relocation    
    ,vm.VisaName    
    ,TotalYears=(Select top 1 TotalYears from ResumeExperiences RE WITH (NOLOCK)     
        LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID    
         Where RE.ResumeID = CR.ResumeID Order by ExperienceDetailID ASC)    
    ,cs.MinSalary    
    ,cs.MaxSalary    
    ,CandidateSkills=STUFF((    
     SELECT  ', ' + sm.SkillName    
     FROM SkillMaster SM WITH (NOLOCK)    
      INNER JOIN SkillDetail SD WITH (NOLOCK) ON SD.SkillID = SM.SkillID    
      INNER JOIN SkillDetailPriorityLevel SDPL WITH (NOLOCK) ON SD.SkillDetailID=SDPL.SkillDetailID    
      INNER JOIN ResumeSkills RS WITH (NOLOCK) ON RS.SkillsID = SD.SkillsID    
      INNER JOIN CandidateResume CR WITH (NOLOCK) ON CR.ResumeID = RS.ResumeID    
     WHERE CR.CandidateID = Cm.CandidateID    
     ORDER BY SDPL.PriorityLevel DESC    
               
     FOR XML Path('')    
     ), 1, 1, '')    
    ,PreferredCity = STUFF((SELECT ', ' + RCityM.CityName FROM CandidateRelocation CRL     
     LEFT JOIN CityMaster RCityM WITH (NOLOCK) ON RCityM.CityID = CRL.CityID    
      WHERE CRL.CandidateID = CM.CandidateID    
      FOR XML PATH ('')),1,2,'')    
    ,PreferredState = STUFF((SELECT ', ' + RSM.StateName FROM CandidateRelocation CRL     
     LEFT JOIN StateMaster RSM WITH (NOLOCK) ON  RSM.StateID = CRL.StateID     
      WHERE CRL.CandidateID = CM.CandidateID    
      FOR XML PATH ('')),1,2,'')    
    
    ,Rmatch.Score    
    ,Miles  =     
     (CASE WHEN @StartLatitude IS NOT NULL THEN    
      ISNULL((Select top 1 ISNULL(ROUND((@geo1.STDistance(GEOGRAPHY::Point(zmst.Latitude,zmst.Longitude, 4326)))/ 1609.344, 2),0)    
      FROM ZIPCodeMaster zmst WITH(NOLOCK)      
      INNER JOIN CityMaster CMst WITH(NOLOCK)    
       ON CMst.CityID=zmst.CityID    
      INNER JOIN StateMaster SMst WITH(NOLOCK)    
       ON SMst.StateID=CMst.StateID    
      WHERE zmst.CompanyID=@CompanyID     
       AND zmst.Latitude is not null     
       AND zmst.Longitude is not null     
       AND SMst.CountryID = @CounytryID    
       AND zmst.ZIPCodeID = AM.ZIPCodeID    
          
    ),0) ELSE 0 END ),  AM.ZIPCodeID    
    ,CandidateLoc=CONCAT( AM.Latitude, ',',AM.Longitude)    
    ,RequirmentLoc=CONCAT( @OLat,',',@OLong )    
    ,   ISNULL(CRFtxn.IsFeedbackHelpful,0) AS IsFeedbackHelpful    
    , ISNULL(CRFtxn.FeedbackComments,'') AS FeedbackComment    
    ,ISNULL(CRFtxn.ResumeFeedback,'') AS SelectedFeedback    
    ,Rmatch.RequirementID    
    ,Rmatch.CreatedDate as RMCreatedDate    
    --,COUNT(0) over() AS TotalCount    
    -----, CCT.addressID as CandAdd, AM.ZIPCodeID as zipc    
    FROM CandidateMaster CM WITH (NOLOCK)     
    LEFT JOIN CandidateResume CR WITH (NOLOCK) ON CR.CandidateID = CM.CandidateID    
    LEFT JOIN candidateCONtacttxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.candidateID        
    LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID    
        
    LEFT JOIN CandidateVisa cv WITH (NOLOCK) ON cv.CandidateID = CM.CandidateID    
    LEFT JOIN VisaMaster VM WITH (NOLOCK) ON vm.VisaID = cv.VisaID    
    --LEFT JOIN ResumeExperiences RE WITH (NOLOCK) ON RE.ResumeID = CR.ResumeID    
    --LEFT JOIN ExperienceDetail ED WITH (NOLOCK) ON ED.ExperiencesID = RE.ExperiencesID    
    --LEFT JOIN ExperienceJobTitle EJT WITH (NOLOCK) ON EJT.ExperienceDetailID = ED.ExperienceDetailID    
    LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON cs.CandidateID = cm.CandidateID    
    LEFT JOIN dbo.Beta_vw_CandidateJobTypes CJT WITH (NOLOCK) ON CJT.CandidateID = CM.CandidateID    
    --LEFT JOIN #tmpZip zip1 ON zip1.ZIPCodeID=AM.ZIPCodeID    
    LEFT OUTER JOIN ( SELECT s.CandidateID ,COUNT(1) AS SubmissionHistory    
      FROM Selection S WITH (NOLOCK)    
       INNER JOIN MultipleSelection MS WITH (NOLOCK) ON s.SelectionID = MS.SelectionID    
      WHERE ms.ActionTaken>=3    
      GROUP BY s.CandidateID    
     ) AS cand ON cand.CandidateID = CM.CandidateID    
    LEFT JOIN (SELECT CandidateID    
       ,SUM(CASE WHEN cfg.Flagid=5 THEN 1 ELSE 0 END) IsHotListed    
       ,SUM(CASE WHEN cfg.Flagid=14 THEN  1 ELSE 0 END) IsDNC    
      FROM CandidateFlag cfg WITH (NOLOCK)    
                        WHERE  cfg.FlagID IN(5,14)     
      GROUP BY cfg.CandidateID    
      ) FLAGS on FLAGS.CandidateID=cm.CandidateID    
    INNER JOIN TempResumeMatch Rmatch WITH(NOLOCK)     
      ON Rmatch.CandidateID=CM.CandidateID    
      LEFT OUTER JOIN CandidateResumeFeedbackHelpfulTxn CRFtxn WITH(NOLOCK)      
      ON CRFtxn.CandidateID = Rmatch.CandidateID    
    WHERE Rmatch.RequirementID=@RequirementID     
    )    
    , TotalCountCTE AS    
    (    
     SELECT COUNT(*) AS TotalCount    
     FROM SPResult    
    )    
    
    SELECT SPResult.*, TotalCountCTE.TotalCount    
    FROM SPResult    
    CROSS JOIN TotalCountCTE    
    ORDER BY SPResult.RMCreatedDate ,    
     CASE WHEN @OrderBy = 'Email' and @SortBy='ASC' THEN   Email    
       END ASC,    
      CASE WHEN @OrderBy = 'Email' and @SortBy='DESC' THEN Email    
       END DESC,     
      CASE WHEN @OrderBy = 'FirstName' and @SortBy='ASC'  THEN FirstName    
       END ASC,    
      CASE WHEN @OrderBy = 'FirstName' and @SortBy='DESC' THEN FirstName    
       END DESC,    
         CASE WHEN @OrderBy = 'CandidateID' and @SortBy='ASC'  THEN CandidateID    
           END DESC,    
         CASE WHEN @OrderBy = 'CandidateID' and @SortBy='DESC' THEN CandidateID    
           END DESC,    
      CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='ASC'  THEN ProfileUpdatedOn    
           END ASC,    
      CASE WHEN @OrderBy = 'ProfileUpdatedOn' and @SortBy='DESC' THEN ProfileUpdatedOn    
           END DESC,    
      CASE WHEN @OrderBy = 'Miles' and @SortBy='ASC'  THEN  Miles    
           END ASC,    
      CASE WHEN @OrderBy = 'Miles' and @SortBy='DESC' THEN  Miles    
           END DESC,    
      CASE WHEN @OrderBy = 'Score' and @SortBy='ASC'  THEN Score    
           END ASC,    
      CASE WHEN @OrderBy = 'Score' and @SortBy='DESC' THEN Score    
           END DESC          
    OFFSET @FirstRec Rows    
    FETCH NEXT @PageSize Rows ONLY    
    OPTION (RECOMPILE);    
        
   SET NOCOUNT OFF;    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.uspErrorHandling    
 END CATCH;    
END

GO

