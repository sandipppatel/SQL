
                
CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedUser1]                
/*                
Author  : Haresh Kyada                
Created On : 22/10/2018                
Description : CandidateMatches Assessment details...............                
Parameters : EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,700,1,46138,'""',0,12                   
     EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,25378,N'DEN'                
     EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,121269,null,NULL,1,0                        
                   
Note  :  @RequirementID is compulsory. If RequirementID is null or '' or 0 then No Result is shown.                
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,NULL,'sumit'                
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment] 1,50,1,33222,null                
   EXEC  [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedUser]  1,50,1,121269,null,NULL,1,0                
-Change History                 
--SR.No       Name             Date                 Changes                                         Reason                
--1      Sunil Jadhav     21 Aug 2024        Added Score & MatchStatus for candidates         Enhancement of features                
--2      Brijesh Dixit    17-Jan-2025    CAB 11220                
--3      Brijesh Dixit    3-Jan-2025     CAB 11220 - enhancement          
--4    Vishakha thorave   11-june-2025   updated the select query to get JobFitScore    
                
*/                
--DECLARE                
@PageNo INT = 1                
,@PageSize INT = 20                
,@ActionID INT  =1                
,@RequirementID INT  =NULL                  
,@Search VARCHAR(2000)='""'                
,@FilterBy BIT =NULL                
,@CompanyID TINYINT=NULL                
,@IsSearchByArtieUser BIT=1                
AS                
BEGIN                
 BEGIN TRY                
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED                
  SET NOCOUNT ON                
  IF (@SEARCH = '' OR @SEARCH IS NULL)                
   BEGIN                 
    SET @SEARCH = '""';                
   END                
                  
  IF @FilterBy=0                
   BEGIN                
    SET @FilterBy=NULL                
   END                
                
  DECLARE @firstRecord INT                
  SET @firstRecord = (@pageNo - 1) * @pageSize                
                
  DECLARE @OLat FLOAT,@OLong FLOAT                
  --Delete Temp if Exists                
  IF OBJECT_ID('tempdb..#tmpZip') IS NOT NULL                
   BEGIN                
    DROP TABLE #tmpZip                
   END                
  IF OBJECT_ID('tempdb..#tmpData') IS NOT NULL                
   BEGIN                
    DROP TABLE #tmpData                
   END                
                
  CREATE TABLE #tmpZip (ZIPCodeID INT,Latitude DECIMAL,Longitude DECIMAL,Miles DECIMAL)                
   SELECT @OLat=zm.Latitude                
    ,@OLong=zm.Longitude                 
    FROM RequirementMaster rm                
    INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID                
    INNER JOIN AddressMaster AM WITH (NOLOCK) ON am.AddressID=RL.AddressID                
    INNER JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID                
    WHERE rm.RequirementID=@RequirementID                
                  
   DECLARE @GEO1 GEOGRAPHY=NULL                
                
   --==================================================                
   IF @OLat IS NOT NULL AND @OLong IS NOT NULL                
    BEGIN                
     SET @geo1= GEOGRAPHY::Point(@OLat, @OLong, 4326)                     
    END                   
   --========================================================================                
   DECLARE @ArtieUser INT=0                
   SET @ArtieUser=(SELECT CAST(KeyValue as INT) FROM AppConfig WITH(NOLOCK) Where KeyText='ArtieUser')                
                
   ;WITH CTE AS (                
  SELECT COUNT(1) OVER () TotalCount,* from                
   (Select                 
   ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),CM.CandidateID) AS CandidateName                
   ,CM.Home                
   ,CM.Mobile                
   ,CM.Fax                
   ,CM.Work                
   ,CM.WorkExt                
   ,ms.ActionTakenDate                
   ,ISNULL(PM.PriorityText,'--')AS PriorityText                
   ,PM.PriorityID                
   ,cs.MinSalary                
   ,cs.MaxSalary                
   ,PT.PayRateTypeText                
   ,CASE WHEN cs.IsNegotiable=1 THEN 'Negotiable/Open' END AS IsNegotiable                
   ,UM.DisplayUserName AS SubmittedBy                
   ,UM.UserID AS SubmittedByID                
   ,CM.CandidateID            
   ,S.RequirementID                
   ,S.SelectionID                 
   ,CONCAT( AM.Latitude, ',',AM.Longitude) as CandidateLoc                  
   ,CONCAT( @OLat,',',@OLong ) as RequirmentLoc                   
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)                 
    LEFT JOIN CallConversation cc WITH (NOLOCK)                 
     ON cc.CallConversationID=cct.CallConversationID                    
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID                 
    --and  cc.TemplateID not in(12,19)                
    )                  
   as CallConfirmed                 
   ,(SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK)                 
        inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID                
        inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID                
        inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID                
       where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()                
    )                  
   as PreviousSubmittedConfirmed 
	,(SELECT 
		CASE WHEN flagID = 27 THEN 1 
		ELSE 0 
		END 
		FROM candidateflag f where f.CandidateID = CM.CandidateID and f.flagID =27 ) AS IsTalentShowcase
   ,CandidateFlagStatus=CF.candidateID                
   ,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans                  
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end                
   ,ISNULL(VM.VisaName,' -- ') AS VisaStatus                
   ,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)                
        THEN 1 ELSE 0 END                
   ) as IsCandidateFromCareerSite                
   ,CASE WHEN @OLat IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AM.Latitude,0),ISNULL(AM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  as Miles                
   --,zm.Miles                
   ,ISNULL([Score],0) AS [Score]           
   ,[OverallScore] AS [JobFitScore]          
   ,CONCAT(                
                    CASE                 
                        WHEN ISNULL(MustHaveSkillsMatched, '') <> '' THEN 'Must Have Skills: ' + MustHaveSkillsMatched + ' ;'                 
                        ELSE ''                 
                    END,                
                    CASE                 
                        WHEN ISNULL(TechnicalSkillsMatched, '') <> '' THEN 'Technical Skills: ' + TechnicalSkillsMatched + ' ;'                 
                        ELSE ''                 
                    END,                
                    CASE                 
                        WHEN ISNULL(NicetoHaveMatched, '') <> '' THEN 'Nice to Have Skills: ' + NicetoHaveMatched                 
                        ELSE ''                 
                    END                
                    ) AS MatchStatus,                
  Flags.UnSubscribedSMS                
  FROM Selection S WITH (NOLOCK)                
  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID                
  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID                
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID         LEFT JOIN AIDataLake.dbo.JobFitAnalysis JT WITH (NOLOCK) ON JT.CandidateID = CM.CandidateID and JT.RequirementID=@RequirementID              
  LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID                
  LEFT JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON AM.addressID = CCT.addressID                
  --LEFT JOIN #tmpZip ZM WITH (NOLOCK) ON AM.ZIPCodeID=ZM.ZIPCodeID                
  LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID                
  LEFT JOIN PriorityMaster PM WITH (NOLOCK) ON pm.PriorityID= S.PriorityID                
  LEFT JOIN CandidateSalary CS WITH (NOLOCK) ON CS.CandidateID= CM.CandidateID                
  LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID                
  LEFT JOIN ResumeMatch RSM WITH(NOLOCK) ON RSM.CandidateID=CM.CandidateID AND RSM.RequirementID=@RequirementID                 
  LEFT JOIN [AIDataLake].[DBO].ResumeMatchDetail RMD WITH(NOLOCK) ON RMD.CandidateID=CM.CandidateID AND RMD.RequirementID=@RequirementID                
  LEFT JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= CS.PayRateTypeID                
  LEFT JOIN Beta_vw_Candidate_Flags Flags ON Flags.CandidateID=CM.CandidateID                 
  LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID                
  LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)                 
   ON Hired.CandidateID = CM.CandidateID                
  LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID                
  LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID                
                
  WHERE S.CompanyID=@CompanyID                
   AND SS.ActionID =@ActionID                 
   AND MS.ActionTaken=@ActionID                 
   AND S.RequirementID=@RequirementID                
   --AND ((@IsSearchByArtieUser=1 AND UM.userID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND UM.userID <> @ArtieUser))                
   AND (                
    ( @SEARCH <> '""' and                 
     (CONTAINS(( cm.FirstName,                
        cm.LastName,                
        cm.Email,                
        cm.Home,                
        cm.Work,                
        cm.Mobile,                
        cm.Mobile                
      ),@SEARCH)                
     OR EXISTS                      
      (SELECT 1 FROM CandidateResume CR WITH (NOLOCK)                 
       LEFT JOIN ResumeSkills RS WITH(NOLOCK)                 
        ON RS.ResumeID = CR.ResumeID                
       LEFT JOIN SkillDetail SD WITH(NOLOCK)                
        ON SD.SkillsID = RS.SkillsID                
       LEFT JOIN SkillMaster SM WITH(NOLOCK)                
        ON  SM.SkillID = SD.SkillID                
        WHERE CONTAINS(SkillName, @SEARCH)                
        AND CR.CandidateID = CM.CandidateID)                
                     
     OR                       
       CONTAINS(DisplayUserName, @Search)                
     OR                 
      Contains(CR.ResumeContent,@Search)                  
     )                
    )                
    OR (@SEARCH = '""' or @SEARCH is null) and 1=1)                 
                     
   )mmss                 
   WHERE ISNULL(mmss.PreviousSubmittedConfirmed,0)>=                
    CASE WHEN @FilterBy IS NOT NULL THEN                 
     mmss.PreviousSubmittedConfirmed                
    ELSE                 
     0                 
    END                
    )                
                
                    
    SELECT * INTO #tmpData                
    FROM CTE                
                
                
    --SELECT * INTO #tmpFilteredData                
    --FROM #tmpData                
    --WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser)                
                
                    
    DECLARE @datacount INT=0                
    SET @datacount=(SELECT COUNT(0) FROM #tmpData WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser))                
                
    IF(@datacount > 0 )                
    BEGIN                
     SELECT *,                
     ArtieCount=(SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID = @ArtieUser),                
     RecruiterCount= (SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID <> @ArtieUser)                
     FROM #tmpData                  
     WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser)                
                
    ORDER BY IsTalentShowcase DESC, CASE WHEN PriorityID = 1 and (CallConfirmed is null OR CallConfirmed = 0) THEN                 
     PriorityID                
    WHEN PriorityID = 1 and CallConfirmed >0 THEN                 
     CallConfirmed                
    WHEN PriorityID <> 1 THEN                 
     PriorityID                 
    END, ActionTakenDate DESC                 
    Offset @firstRecord ROWS                   
    FETCH NEXT @pageSize rows ONLY                
                
    END                
   ELSE                
    BEGIN                
    SELECT * FROM                 
    (SELECT 1 a,                
    ArtieCount=(SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID = @ArtieUser),                
    RecruiterCount= (SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID <> @ArtieUser) ) a                    
    LEFT JOIN                 
    ( SELECT  *                 
    FROM #tmpData                 
    WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser)                
                
    ORDER BY CASE WHEN PriorityID = 1 and (CallConfirmed is null OR CallConfirmed = 0) THEN                 
     PriorityID                
    WHEN PriorityID = 1 and CallConfirmed >0 THEN                 
     CallConfirmed                
    WHEN PriorityID <> 1 THEN                 
     PriorityID                 
    END, ActionTakenDate DESC                 
    Offset @firstRecord ROWS                   
    FETCH NEXT @pageSize rows ONLY                
    ) b ON 1=1                
                    
    END                
                
    select IsTLApproved from RequirementUserTxn where RequirementID = @RequirementID          
          
 SELECT           
    CASE           
        WHEN EXISTS (          
            SELECT 1           
            FROM AIDataLake.DBO.JobFitAnalysisMatchingParameters          
            WHERE RequirementId = @RequirementID          
        )           
        THEN 1           
        ELSE 0           
    END AS IsMatchingParameters;          
                      
                
  DROP TABLE #tmpZip                
  DROP TABLE #tmpData                
  SET NOCOUNT OFF                
 END TRY                
                
 BEGIN CATCH                
  EXEC uspErrorHandling                
 END CATCH;                
END

GO

