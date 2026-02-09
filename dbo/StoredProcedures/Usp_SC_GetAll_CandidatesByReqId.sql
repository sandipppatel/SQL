
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_CandidatesByReqId]      
-- =============================================      
-- Author  : Aravindhan      
-- Create date : 04-Mar-2022      
-- Description : Get all Candidate details by Requirement ID      
-- =============================================      
-- Modified By : Aravindhan        
-- Modified Date :06-May-2022       
-- Description : Included mapping client check for Qualified Submission       
-- =============================================      
-- Modified By : Aravindhan        
-- Modified Date :20-May-2022       
-- Description : Changes on freetxt filter, multiple tags search included      
-- =============================================      
-- Modified By : Aravindhan        
-- Modified Date :08-Aug-2022       
-- Description : 1) Rejected Candidates included in the list of matching candidate tab selectin script      
   --   2) Changes for listing Total candidates when Total Candidate count panel is clicked    
-- =============================================      
-- Modified By  : Sunil Jadhav      
-- Modified Date :04-July-2025       
-- Description  : selecting Qualification in  & Fixed duplication comming from TotalYears Column with TotalCount mismatch fix    
-- =============================================    
-- Modified By  : Aravindhan     -- Modified Date :04-July-2025        
-- Description  : Adding actionID = 10 (Withdrawn) to make the count match with Req Listing  
-- =============================================   
-- =============================================      
-- Modified By  : Sunil Jadhav      
-- Modified Date :04-July-2025       
-- Description  : selecting Qualification in  & Fixed duplication comming from TotalYears Column with TotalCount mismatch fix    
-- =============================================   
-- Modified By    : Haresh Kyada    
-- Modified Date  : 07-Aug-2025    
-- Description    :    
--  - Added 'CurrentStatus' field to display the latest candidate status    
--    based on action taken (e.g., Submission, Interview, Offered, etc.)    
--  - Pulled latest interview result if status is 'Interview'    
--  - Ensured ordering by most recent ActionTakenDate   
-- =============================================      
-- Modified By  : Vaibhavi Raval      
-- Modified Date : 7 Aug 2025  
-- Description  :  Added IsAskForResume output column to check for masking  
-- =============================================  
  /* EXEC Usp_SC_GetAll_CandidatesByReqId       
  @ClientID = 539,      
  @RequirementID = 129448,      
  @Candidates = 'All'      
  */         
-- =============================================      
/*      
  EXEC Usp_SC_GetAll_CandidatesByReqId       
  @ClientID = 110,       
  @CityIDs = '16582',      
  @SourceIDs = 12      
    
 EXEC Usp_SC_GetAll_CandidatesByReqId       
  @ClientID = 115,      
  @RequirementID = 14424,      
  @Candidates = 'TotalCandidates'      
      
 EXEC Usp_SC_GetAll_CandidatesByReqId       
  @ClientID = 3462,      
  @RequirementID = 33579,      
  @Candidates = 'All',      
  @FreeTextSearch = 'Ilia,Jem'      
  @CityIDs = 'Sayreville'      
       
 EXEC Usp_SC_GetAll_CandidatesByReqId       
  @ClientID = 110,      
  @RequirementID = 2508,      
  @Candidates = 'All'      
     
  @CandidateSourceMasterIDs = 12,      
  @CityIDs = '16582',      
  @Skills = 'BCA Assay'      
  Select Top 20 * from requirementMaster Order by 1 desc      
    
  EXEC Usp_SC_GetAll_CandidatesByReqId               
  @ClientID = 254,              
  @RequirementID = 124776,              
  @Candidates = 'All'       
  ,@CompanyID = 1    
*/     
-- =============================================      
--DECLARE    
@PageNo AS INT = 1,      
@PageSize AS INT = 20,        
@OrderBy AS VARCHAR(250) = 'Date',      
@SortBy AS VARCHAR(10) = 'DESC',      
@ClientID AS INT = 0,      
@RequirementID AS INT = 0,      
@CityIDs AS VARCHAR(2000) = NULL,      
@CandidateSourceMasterIDs AS VARCHAR(2000) = NULL,      
@Skills AS VARCHAR(2000) = NULL,      
@Candidates AS VARCHAR(100) = 'All',      
@Experience AS INT = 0,      
@Miles AS INT = 0,      
@ZipCode AS VARCHAR(10) = NULL,      
@FreeTextSearch AS VARCHAR(200) =NULL,      
@UserID INT=0,      
@StateNames AS VARCHAR(2000) = NULL,      
@ZipcodeNames AS VARCHAR(2000) = NULL,     
@ActionID INT=0,      
@CompanyID INT=1    
AS      
BEGIN      
 BEGIN TRY      
 SET NOCOUNT ON;      
      
  DECLARE @FirstRecord INT = (@PageNo - 1) * @PageSize;      
      
  DECLARE @HighLatitude FLOAT;      
  DECLARE @LowLatitude FLOAT;      
  DECLARE @HighLongitude FLOAT;      
  DECLARE @LowLongitude FLOAT;      
  DECLARE @StartLatitude FLOAT;      
  DECLARE @StartLongitude FLOAT;      
  DECLARE @LatitudeRange FLOAT;      
  DECLARE @LongitudeRange FLOAT;      
      
  CREATE TABLE #CandidateSearch(CandidateID INT);       
  CREATE TABLE #FinalCandidateSearch(CandidateID INT,RowNum INT);       
        
  DECLARE @cnt INT=1      
              
  IF @ClientID>0      
   BEGIN      
    --select mapping client With SourceAbled   
    -- Create temp table  
    IF OBJECT_ID('tempdb..#LatestCandidateStatus') IS NOT NULL  
     DROP TABLE #LatestCandidateStatus;  
    SELECT TOP 1 WITH TIES  
     S.CandidateID,  
     S.RequirementID,  
     CurrentStatus =   
      CASE   
       WHEN SS.ActionID = 3 AND SM.SubmissionStatus = 2 THEN 'Submission'  
       WHEN SS.ActionID = 3 AND SM.SubmissionStatus = 1 THEN 'Ready To Submit'  
       WHEN SS.ActionID = 4 THEN 'Shortlisted'  
       WHEN SS.ActionID = 5 THEN   
        CASE   
         WHEN IRM.InterviewResultText IS NOT NULL THEN 'Interview ' + IRM.InterviewResultText  
         ELSE 'Interview'  
        END  
       WHEN SS.ActionID = 6 THEN 'Offered'  
       WHEN SS.ActionID = 7 THEN 'Offer Accepted'  
       WHEN SS.ActionID = 9 THEN 'Rejected'  
       ELSE ''  
      END,  
     MSub.ActionTakenDate  
    INTO #LatestCandidateStatus  
    FROM Selection S WITH (NOLOCK)  
    LEFT JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID  
    LEFT JOIN MultipleSelection MSub WITH (NOLOCK) ON MSub.SelectionID = SS.SelectionID  
    LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID  
    LEFT JOIN SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID = sTxn.SubmissionID  
    LEFT JOIN InterviewTXN IT WITH (NOLOCK) ON IT.MultipleSelectionID = MSub.MultipleSelectionID AND MSub.ActionTaken = 5  
    LEFT JOIN InterviewMaster IM WITH (NOLOCK) ON IM.InterviewID = IT.InterviewID  
    LEFT JOIN InterviewResultMaster IRM WITH (NOLOCK) ON IRM.InterviewResultID = IM.InterviewResultID  
    WHERE MSub.ActionTakenDate IS NOT NULL   
     AND S.RequirementID = @RequirementID  
    ORDER BY ROW_NUMBER() OVER (PARTITION BY S.CandidateID, S.RequirementID ORDER BY MSub.ActionTakenDate DESC);  
  
      
  
    SELECT @ClientID=@ClientID     
      
    IF (@Candidates IS NOT NULL AND @Candidates <> '')      
     BEGIN      
      IF(@ActionId = 0 AND @Candidates = 'All')      
       BEGIN      
        INSERT INTO #CandidateSearch      
        SELECT DISTINCT       
         Rmatch.CandidateID      
        FROM Resumematch Rmatch  WITH (NOLOCK)      
        INNER JOIN Requirementmaster REQ WITH (NOLOCK) ON REQ.RequirementID = Rmatch.RequirementID     
        WHERE REQ.ClientID = @ClientID AND REQ.RequirementID = @RequirementID     
        AND Req.CompanyID=@CompanyID    
      
        INSERT INTO #CandidateSearch  
        SELECT DISTINCT  TSubmission.CandidateId                  
        FROM vw_Submission TSubmission WITH (NOLOCK)                    
        WHERE  TSubmission.SubmissionStatus in (2)      
         AND TSubmission.RequirementID = @RequirementID      
         AND TSubmission.ClientID = @ClientID      
         AND TSubmission.CompanyID=@CompanyID    
         AND TSubmission.ActionID NOT IN (8, 9,10)  
       END      
      IF(@ActionId = 0 AND @Candidates = 'PotentialMatches')      
       BEGIN      
        INSERT INTO #CandidateSearch      
        SELECT DISTINCT Rmatch.CandidateID      
        FROM Resumematch Rmatch WITH (NOLOCK)      
        INNER JOIN Requirementmaster REQ WITH (NOLOCK) ON REQ.RequirementID = Rmatch.RequirementID      WHERE  REq.CompanyID=@CompanyID    
         AND REQ.ClientID = @ClientID   
         AND REQ.RequirementID = @RequirementID      
         AND Rmatch.CandidateID   
         NOT IN (SELECT candidateID from selection WITH (NOLOCK) Where RequirementID = @RequirementID)      
       END      
      IF(@ActionId = 0 AND @Candidates = 'QualifiedSubmission')      
       BEGIN      
        INSERT INTO #CandidateSearch   
        SELECT DISTINCT  TSubmission.CandidateId                  
        FROM vw_Submission TSubmission WITH (NOLOCK)                    
        WHERE  TSubmission.SubmissionStatus in (2)      
         AND TSubmission.RequirementID = @RequirementID      
         AND TSubmission.ClientID = @ClientID      
         AND TSubmission.CompanyID=@CompanyID    
         AND TSubmission.ActionID NOT IN (8, 9,10)    
       END      
        
      IF(@ActionId > 0)      
       BEGIN      
        INSERT INTO #CandidateSearch      
        SELECT S.CandidateID              
        FROM  requirementMAster RM  WITH (NOLOCK)      
        LEFT JOIN Selection S WITH (NOLOCK)      
         ON RM.RequirementID = S.RequirementID      
        LEFT JOIN SingleSelection SS WITH (NOLOCK)      
         ON SS.SelectionID=s.SelectionID      
        LEFT JOIN MultipleSelection MSub WITH (NOLOCK)      
         ON MSub.SelectionID = SS.SelectionID AND MSub.ActionTaken=3      
        LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)      
         ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID      
        LEFT JOIN SubmissionMaster SM WITH (NOLOCK)      
         ON SM.SubmissionID = sTxn.SubmissionID      
        WHERE S.RequirementID = @RequirementID      
         AND RM.ClientID = @ClientID     
         AND RM.CompanyID=@CompanyID    
         AND (SS.ActionID >= 3)       
         AND (SS.ActionID NOT IN (8))                 
       END      
     END    
          
    IF @CityIDs IS NOT NULL AND @CityIDs IS NOT NULL      
     BEGIN      
      SET @cnt=@cnt +1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT Cand.CandidateID       
      FROM #CandidateSearch Cand WITH (NOLOCK)      
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)      
       ON CCT.CandidateID = cand.CandidateID      
      INNER JOIN AddressMASter AM WITH (NOLOCK)      
       ON AM.AddressID = CCT.AddressID      
      INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)      
       ON AM.ZIPCodeID = ZCM.ZIPCodeID      
      INNER JOIN CityMaster CM WITH (NOLOCK)      
       ON CM.CityID = ZCM.CityID              
      WHERE CM.CityName IN (SELECT data FROM dbo.Udf_SC_Split(@CityIDs,','))     
     END      
     
    IF @CandidateSourceMasterIDs IS NOT NULL AND @CandidateSourceMasterIDs != '0'      
     BEGIN      
      SET @cnt=@cnt +1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT Cand.CandidateID       
      FROM #CandidateSearch Cand WITH (NOLOCK)      
      INNER JOIN CandidateMaster CM WITH (NOLOCK)      
       ON CM.CandidateID=cand.CandidateID      
      LEFT JOIN CandidatePortal PM       
       ON PM.CandidateID = Cand.CandidateID             
      WHERE PM.PortalID IN (SELECT CAST(data AS INT) FROM dbo.Udf_SC_Split(@CandidateSourceMasterIDs,','))   
     END      
      
    IF @Skills IS NOT NULL AND @Skills <> ''      
     BEGIN      
      SET @cnt=@cnt +1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT Cand.CandidateID       
      FROM #CandidateSearch cand      
      INNER JOIN CandidateResume CR WITH (NOLOCK)       
       ON Cand.CandidateID = CR.CandidateID      
      INNER JOIN ResumeSkills RS WITH (NOLOCK)       
       ON CR.ResumeID = RS.ResumeID      
      LEFT join SkillDetail SD WITH (NOLOCK)       
       ON RS.SkillsID = SD.SkillsID      
      LEFT join SkillMaster SM WITH (NOLOCK)       
       ON SD.SkillID = SM.SkillID      
      WHERE SM.SkillName IN (SELECT data FROM dbo.Udf_SC_Split(@Skills,','))                     
     END      
        
    IF @Experience IS NOT NULL AND @Experience <> 0      
     BEGIN      
      SET @cnt=@cnt +1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT WCE.CandidateID       
      FROM #CandidateSearch cand      
      INNER JOIN VW_SC_CandidateExperience WCE WITH(NOLOCK)           
       ON WCE.CandidateID=cand.CandidateID      
      WHERE --WCE.TotalYears = @Experience              
          WCE.TotalYears IS NOT NULL AND  
       (  
       (@Experience <= 1 AND WCE.TotalYears <= 1)  
        OR (@Experience > 1 AND @Experience <= 3 AND WCE.TotalYears > 1 AND WCE.TotalYears <= 3)  
        OR (@Experience > 3 AND @Experience <= 5 AND WCE.TotalYears > 3 AND WCE.TotalYears <= 5)  
        OR (@Experience > 5 AND @Experience <= 10 AND WCE.TotalYears > 5 AND WCE.TotalYears <= 10)  
        OR (@Experience > 10 AND WCE.TotalYears > 10)  
       )  
     END;      
        
    IF @FreeTextSearch != '""'       
     BEGIN       
      SET @cnt=@cnt +1        
      INSERT INTO #CandidateSearch        
      SELECT DISTINCT CBD.CandidateID       
      FROM #CandidateSearch cand      
      INNER JOIN vw_SC_CandidateBasicDetail CBD WITH(NOLOCK)      
       ON CBD.CandidateID = Cand.CandidateID      
      AND EXISTS       
      (SELECT value FROM STRING_SPLIT(@FreeTextSearch, ',')                  
      WHERE dbo.UDF_SC_TrimX(value)<>'' AND (cbd.candidatename like '%'+ value+'%')  )      
     END      
            
    IF @StateNames IS NOT NULL AND @StateNames IS NOT NULL      
     BEGIN      
      SET @Cnt=@Cnt+1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT Cand.CandidateID       
      FROM #CandidateSearch Cand WITH (NOLOCK)      
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)      
       ON CCT.CandidateID = cand.CandidateID      
      INNER JOIN AddressMASter AM WITH (NOLOCK)      
       ON AM.AddressID = CCT.AddressID      
      INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)      
       ON AM.ZIPCodeID = ZCM.ZIPCodeID      
      INNER JOIN CityMaster CM WITH (NOLOCK)      
       ON CM.CityID = ZCM.CityID        
      LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)      
       ON SM.StateID = CM.StateID      
      WHERE SM.StateName IN (SELECT Data FROM dbo.Udf_SC_Split(@StateNames,','))            
     END      
      
    IF @ZipcodeNames IS NOT NULL AND @ZipcodeNames IS NOT NULL      
     BEGIN      
      SET @Cnt=@Cnt+1      
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT Cand.CandidateID       
      FROM #CandidateSearch Cand WITH (NOLOCK)      
      INNER JOIN CandidateContactTxn CCT WITH (NOLOCK)      
       ON CCT.CandidateID = cand.CandidateID      
      INNER JOIN AddressMASter AM WITH (NOLOCK)      
       ON AM.AddressID = CCT.AddressID      
      INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK)      
       ON AM.ZIPCodeID = ZCM.ZIPCodeID      
      INNER JOIN CityMaster CM WITH (NOLOCK)      
       ON CM.CityID = ZCM.CityID        
      LEFT OUTER JOIN StateMaster SM WITH (NOLOCK)      
       ON SM.StateID = CM.StateID      
      WHERE ZCM.ZIPCode IN (SELECT Data FROM dbo.Udf_SC_Split(@ZipcodeNames,','))                
     END      
           
    IF @Miles IS NOT NULL AND @Miles <> 0 AND @ZipCode IS NOT NULL AND @ZipCode <> ''       
     BEGIN      
      SET @cnt=@cnt +1      
      SELECT @StartLatitude = Latitude, @StartLongitude = Longitude FROM Zipcodemaster WITH (NOLOCK)      
      WHERE ZipCode = @ZipCode;      
          
      SET @LongitudeRange = @Miles / (((COS(@StartLatitude * PI() / 180) * 6076.0) / 5280.0) * 60);      
      SET @LatitudeRange = @Miles / 69.045454545454545454545454545455;      
      SET @HighLatitude = @StartLatitude + SQRT(@Miles * @Miles / 4766.8999155991);      
      SET @LowLatitude = 2 * @StartLatitude - @HighLatitude;      
      SET @HighLongitude = @StartLongitude + SQRT(@Miles * @Miles / (4784.39411916406 * COS(2 * @StartLatitude / 114.591559026165) * COS(2 * @StartLatitude / 114.591559026165)));      
      SET @LowLongitude = 2 * @StartLongitude - @HighLongitude;      
        
      INSERT INTO #CandidateSearch      
      SELECT DISTINCT  Cand.CandidateID       
      FROM #CandidateSearch Cand WITH (NOLOCK)      
      INNER JOIN vw_SC_CandidateBasicDetail VCD WITH(NOLOCK)      
       ON VCD.CandidateID = Cand.CandidateID      
      WHERE (VCD.Longitude BETWEEN @LowLongitude AND @HighLongitude      
       AND VCD.Latitude BETWEEN @LowLatitude AND @HighLatitude)           
     END      
          
    IF(@ActionID>0)      
     BEGIN      
      SET @Cnt=@Cnt+1      
      INSERT INTO #CandidateSearch      
      SELECT S.CandidateID      
      FROM Selection S WITH (NOLOCK)             
      INNER JOIN SingleSelection SS WITH (NOLOCK)      
       ON SS.SelectionID=s.SelectionID      
      INNER JOIN RequirementMaster RM WITH(NOLOCK)      
       ON RM.RequirementID=S.RequirementID      
      WHERE S.RequirementID = @RequirementID      
       AND RM.ClientID =@ClientID       
       AND SS.ActionID=@ActionID                  
     END      
         
    INSERT INTO #FinalCandidateSearch(CandidateID,RowNum)     
    SELECT  CandidateID,Row_Number() Over(partition by candidateID Order by CandidateID DESC) RowNum    
    FROM #CandidateSearch     
    
    DELETE FROM #FinalCandidateSearch WHERE rownum<>@cnt      
     
    SELECT         
     CBD.CandidateID,       
     CBD.FirstName,      
     CBD.LastName,         
     ISNULL(CBD.FirstName, '')+' '+ISNULL(CBD.LastName, '') AS CandidateName ,      
     CBD.FirstName,      
     CBD.LastName,        
     CBD.Email AS Email,      
     CBD.Mobile AS PhoneNumber,      
     CBD.City,      
     CBD.State,      
     WCE.Experience,      
     WCE.TotalYears,      
     Qualification = STUFF((    
      SELECT ', ' + sm.DegreeName    
      FROM VW_SC_CandidateEducation SM WITH (NOLOCK)    
      WHERE SM.CandidateID = FS.CandidateID    
       AND ((SM.StartDate IS NULL AND SM.DegreeName IS NOT NULL)    
       OR(SM.StartDate IS NOT NULL))    
       ORDER BY  -- If StartDate is NULL, order by DegreeName DESC    
       CASE WHEN SM.StartDate IS NULL THEN SM.DegreeName END DESC,    
       CASE WHEN SM.StartDate IS NOT NULL THEN SM.StartDate END DESC    
      FOR XML PATH('')    
       ), 1, 1, ''),    
     WCE.JobTitleText,      
     DCR.HTMLResumecontent AS CandidateJobDescription,        
     CBD.CreatedDate,      
     COUNT(FS.CandidateID) OVER() AS TotalCount,      
     ReqJobDescription = (select Jm.JobTitleText from jobtitlemaster JM      
     LEFT JOIN RequirementMAster RM ON RM.JobTitleiD =Jm.JobTitleiD       
     where Rm.RequirementID = @RequirementID)       
     ,ut.UserFavouriteTxnID  
     ,LCS.CurrentStatus  
     ,CAST(CASE WHEN AskResume.AskForResumeCnt > 0 THEN 1 ELSE 0 END AS BIT) AS IsAskForResume  
    FROM #FinalCandidateSearch FS       
    INNER JOIN vw_SC_CandidateBasicDetail CBD WITH (NOLOCK)   
     ON CBD.CandidateID = FS.CandidateID      
    LEFT JOIN VW_SC_CandidateExperience WCE WITH (NOLOCK)   
     ON WCE.CandidateID = FS.CandidateID      
    LEFT OUTER JOIN DisplaycandidateResume DCR  WITH (NOLOCK)   
     ON DCR.CandidateID = FS.CandidateID      
    LEFT JOIN UserFavouriteTxn ut WITH(NOLOCK)      
     ON UT.CandidateID=FS.CandidateID AND UT.RequirementID=@RequirementID AND UT.UserID=@UserID      
    LEFT JOIN #LatestCandidateStatus LCS   
     ON LCS.CandidateID = FS.CandidateID AND LCS.RequirementID = @RequirementID  
    LEFT JOIN (SELECT CRRT.CandidateID, COUNT(0) AS AskForResumeCnt FROM CandidateResumeRequestTxn CRRT WITH(NOLOCK)  
       GROUP BY CRRT.CandidateID) AskResume ON AskResume.CandidateID = FS.CandidateID  
    ORDER BY /*Category, MinJAI, MinLAI, Skill*/      
     CASE WHEN @OrderBy = 'Date' AND (@SortBy = 'DESC')      
        THEN CBD.CreatedDate      
       END DESC,      
     CASE      
        WHEN @OrderBy = 'Date'      
          AND (@SortBy = 'ASC')      
        THEN CBD.CreatedDate      
       END ASC,         
     CASE      
        WHEN @OrderBy = 'Experience'      
          AND (@SortBy = 'DESC')      
        THEN WCE.TotalYears      
       END DESC,      
     CASE      
        WHEN @OrderBy = 'Experience'      
          AND (@SortBy = 'ASC')      
        THEN WCE.TotalYears      
       END ASC         
     OFFSET @FirstRecord ROWS FETCH NEXT @PageSize ROWS ONLY      
      OPTION(RECOMPILE);      
        
  END      
      
  DROP TABLE #LatestCandidateStatus;  
  DROP TABLE #CandidateSearch;      
  DROP TABLE #FinalCandidateSearch;      
  SET NOCOUNT OFF;      
 END TRY      
 BEGIN CATCH      
  EXEC uspErrorHandling;      
    END CATCH;      
END

GO

