CREATE   PROCEDURE [dbo].[Beta_usp_CandidateMatches_Assessment_ByAssesedUser]                      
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
--1      Sunil Jadhav     21 Aug 2024           Added Score & MatchStatus for candidates         Enhancement of features                      
--2      Brijesh Dixit    17-Jan-2025           CAB 11220                      
--3      Brijesh Dixit    3-Jan-2025            CAB 11220 - enhancement                
--4      Vishakha thorave 11-june-2025          updated the select query to get JobFitScore          
--5      Sandip Patel     21-July-2025          Add code for displying The Talent Showcase Candidates on the top of list.                    
--6      Shailesh Desai   25-July-2025          Add code for Order by and Sort By      
--7      Sunil Jadhav     08-Aug-2025           Add code for Order by and Sort By by TalentShowCase and then rest       
--8  Hrishikesh Nangare 30 Jul 2025   Added parameter IsFeedbackHelpful in select statement and CandidateResumeFeedbackHelpfulTxn table in the join      
--9.  Sunil Jadhav       08-Sept-2025                 Hide RW Candidate due to security reasons    
--10  Sunil Jadhav       23-Sept-2025                Added RagCount in result set   
--11  Abhishek Thakur  24-Sept-2025   Added source property       For More Detailing 
--12 | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role  Code was remove added again 
*/         
      
--DECLARE                      
@PageNo INT = 1                      
,@PageSize INT = 10                      
,@ActionID INT  =1                      
,@RequirementID INT  =116434                        
,@Search VARCHAR(2000)='""'                      
,@FilterBy BIT =NULL                      
,@CompanyID TINYINT=1                      
,@IsSearchByArtieUser BIT=0      
,@OrderBy     VARCHAR(50)  = 'ActionTakenDate'                                
,@SortBy     VARCHAR(5)  = 'DESC',
@UserID INT=0
AS                      
BEGIN                      
 BEGIN TRY                      
  ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED                      
  SET NOCOUNT ON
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

  DECLARE  @FlagID INT          
  SELECT @FlagID=keyvalue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='Flag.TalentShowCase'      
        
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
   rf.IsFeedbackHelpful AS IsFeedbackHelpful,      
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
   -- Added Property SourceText  
   ,CSM.SourceText  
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
   ,CandidateFlagStatus=CF.candidateID                      
   ,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans                        
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end                      
   ,ISNULL(VM.VisaName,' -- ') AS VisaStatus                      
   ,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)                      
    THEN 1 ELSE 0 END                      
   ) as IsCandidateFromCareerSite                      
   ,CASE WHEN @OLat IS NOT NULL THEN         
    ROUND((@geo1.STDistance(GEOGRAPHY::Point(ISNULL(AM.Latitude,0),ISNULL(AM.Longitude,0), 4326)))/ 1609.344, 2) ELSE 0 END  as Miles                      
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
   Flags.UnSubscribedSMS,          
   CASE WHEN EXISTS(Select 1 from dbo.CandidateFlag CF1 WITH (NOLOCK) WHERE CF1.CandidateID = CM.CandidateID and FlagID = @FlagID)         
    THEN 1 ELSE 0 END TalentShowcase,         
    TalentShowcaseCreatedDate =  (Select CreatedDate from dbo.CandidateFlag CF1 WITH (NOLOCK)         
   WHERE CF1.CandidateID = CM.CandidateID and FlagID = @FlagID)         
                
   FROM Selection S WITH (NOLOCK)                      
   INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID                      
   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID                      
   INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID       
   LEFT JOIN CandidateResumeFeedbackHelpfulTxn rf  WITH (NOLOCK) ON CM.CandidateID = rf.CandidateID      
   LEFT JOIN AIDataLake.dbo.JobFitAnalysis JT WITH (NOLOCK) ON JT.CandidateID = CM.CandidateID and JT.RequirementID=@RequirementID                    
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
   -- Added source text from the CandidateSourceMaster Table  
   LEFT JOIN CandidateSourceMaster CSM WIth (NOLOCK) ON CM.CandidateSourceMasterID=CSM.CandidateSourceMasterID  
   WHERE S.CompanyID=@CompanyID                      
   AND SS.ActionID =@ActionID                       
   AND MS.ActionTaken=@ActionID                       
   AND S.RequirementID=@RequirementID        
   AND (      
        (@PermissionID = 0 AND NOT EXISTS (      
            SELECT 1       
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)      
            WHERE cr.CandidateID = S.CandidateID      
              AND cr.CompanyID = S.CompanyID      
        ))      
        OR      
        (@PermissionID > 0 AND EXISTS (        
            SELECT 1         
            FROM CandidateRangamworksTxn cr WITH (NOLOCK)        
            WHERE cr.CandidateID = S.CandidateID        
              AND cr.CompanyID = S.CompanyID        
        ))      
  )                     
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
  FROM CTE -- Order by TalentShowcaseCreatedDate DESC, TalentShowcase DESC                    
         
       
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
   ,RagCount=(Select Count(CM.CandidateID)     
                       FROM CandidateMaster CM WITH (NOLOCK)                   
                       INNER JOIN ResumeMatchRAGLog RMG WITH (NOLOCK) ON CM.CandidateID=RMG.CandidateID           
                       INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=RMG.RequirementID             
                      WHERE RM.RequirementID=@RequirementID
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
                  AND RMG.Score>= 0.7          
                            AND RM.CompanyID=@CompanyID     
                             )    
   FROM #tmpData                        
   WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser)                      
    ORDER BY CASE WHEN TalentShowcase = 1 THEN 0 ELSE 1 END ASC ,       
    CASE WHEN @OrderBy = 'ActionTakenDate'                                
         AND @SortBy = 'ASC'                                
        THEN ActionTakenDate                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'ActionTakenDate'                                
         AND @SortBy = 'DESC'                                
        THEN ActionTakenDate      
       END DESC,      
       CASE WHEN @OrderBy = 'Mobile'                                
         AND @SortBy = 'ASC'                                
        THEN Mobile                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'Mobile'                                
         AND @SortBy = 'DESC'                                
        THEN Mobile      
       END DESC,      
       CASE WHEN @OrderBy = 'MaxSalary'                                
         AND @SortBy = 'ASC'                                
        THEN MaxSalary                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'MaxSalary'                                
         AND @SortBy = 'DESC'                                
        THEN MaxSalary      
       END DESC,      
       CASE WHEN @OrderBy = 'PriorityText'                                
         AND @SortBy = 'ASC'                                
        THEN PriorityText                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'PriorityText'                                
         AND @SortBy = 'DESC'                                
        THEN PriorityText      
       END DESC,      
       CASE WHEN @OrderBy = 'CandidateName'                                
         AND @SortBy = 'ASC'                                
        THEN CandidateName                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'CandidateName'                                
         AND @SortBy = 'DESC'                                
        THEN CandidateName      
       END DESC ,      
       CASE WHEN @OrderBy = 'VisaStatus'                                
         AND @SortBy = 'ASC'                                
        THEN VisaStatus                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'VisaStatus'                                
         AND @SortBy = 'DESC'                                
        THEN VisaStatus      
       END DESC,      
       CASE WHEN @OrderBy = 'Miles'                                
         AND @SortBy = 'ASC'                                
        THEN Miles                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'Miles'                                
         AND @SortBy = 'DESC'                                
        THEN Miles      
       END DESC,      
       CASE WHEN @OrderBy = 'JobFitScore'                                
         AND @SortBy = 'ASC'                                
        THEN JobFitScore                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'JobFitScore'                                
         AND @SortBy = 'DESC'                           
        THEN JobFitScore      
       END DESC,      
       CASE WHEN @OrderBy = 'Score'                                
         AND @SortBy = 'ASC'                                
        THEN Score                                
       END ASC,                                
       CASE                                
        WHEN @OrderBy = 'Score'                                
         AND @SortBy = 'DESC'                                
        THEN Score      
       END DESC            
  --ORDER BY TalentShowcaseCreatedDate DESC, TalentShowcase DESC ,  CASE WHEN PriorityID = 1 and (CallConfirmed is null OR CallConfirmed = 0) THEN                       
  -- PriorityID                      
  --WHEN PriorityID = 1 and CallConfirmed >0 THEN                       
  -- CallConfirmed                      
  --WHEN PriorityID <> 1 THEN                       
  -- PriorityID                       
  --END, ActionTakenDate DESC                       
  Offset @firstRecord ROWS                         
  FETCH NEXT @pageSize rows ONLY                      
                      
  END                      
  ELSE                      
  BEGIN                      
   SELECT * FROM                       
   (SELECT 1 a,                      
   ArtieCount=(SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID = @ArtieUser),                      
   RecruiterCount= (SELECT Count(CandidateID) FROM #tmpData WHERE SubmittedByID <> @ArtieUser)    
   ,RagCount=(Select Count(CM.CandidateID)     
                       FROM CandidateMaster CM WITH (NOLOCK)                   
                       INNER JOIN ResumeMatchRAGLog RMG WITH (NOLOCK) ON CM.CandidateID=RMG.CandidateID           
                       INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID=RMG.RequirementID             
                      WHERE RM.RequirementID=@RequirementID          
                            AND RMG.Score>= 0.7          
                            AND RM.CompanyID=@CompanyID      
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
  ))    
       ) a                          
   LEFT JOIN                       
   ( SELECT  *                       
   FROM #tmpData                       
   WHERE (@IsSearchByArtieUser=1 AND SubmittedByID = @ArtieUser) OR (@IsSearchByArtieUser=0 AND SubmittedByID <> @ArtieUser)                      
    ORDER BY CASE WHEN TalentShowcase = 1 THEN 0 ELSE 1 END ASC ,      
     CASE WHEN @OrderBy = 'ActionTakenDate'                                
          AND @SortBy = 'ASC'                                
         THEN ActionTakenDate                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'ActionTakenDate'                                
          AND @SortBy = 'DESC'                                
         THEN ActionTakenDate      
        END DESC,      
        CASE WHEN @OrderBy = 'Mobile'                                
          AND @SortBy = 'ASC'                                
         THEN Mobile                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'Mobile'                                
          AND @SortBy = 'DESC'                                
         THEN Mobile      
        END DESC,      
        CASE WHEN @OrderBy = 'MaxSalary'                                
          AND @SortBy = 'ASC'                                
         THEN MaxSalary                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'MaxSalary'                                
          AND @SortBy = 'DESC'                                
         THEN MaxSalary      
        END DESC,      
        CASE WHEN @OrderBy = 'PriorityText'                                
          AND @SortBy = 'ASC'                                
         THEN PriorityText                              
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'PriorityText'                                
          AND @SortBy = 'DESC'                                
         THEN PriorityText      
        END DESC,      
        CASE WHEN @OrderBy = 'CandidateName'                                
          AND @SortBy = 'ASC'                                
         THEN CandidateName                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'CandidateName'                                
          AND @SortBy = 'DESC'                                
         THEN CandidateName      
        END DESC ,      
        CASE WHEN @OrderBy = 'VisaStatus'                                
          AND @SortBy = 'ASC'                                
         THEN VisaStatus                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'VisaStatus'                                
          AND @SortBy = 'DESC'                                
         THEN VisaStatus      
        END DESC,      
        CASE WHEN @OrderBy = 'Miles'                                
          AND @SortBy = 'ASC'                                
         THEN Miles                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'Miles'                                
          AND @SortBy = 'DESC'                                
         THEN Miles      
        END DESC,      
        CASE WHEN @OrderBy = 'JobFitScore'                                
          AND @SortBy = 'ASC'                                
         THEN JobFitScore                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'JobFitScore'                                
          AND @SortBy = 'DESC'                                
         THEN JobFitScore      
        END DESC,      
        CASE WHEN @OrderBy = 'Score'                                
          AND @SortBy = 'ASC'                                
         THEN Score                                
        END ASC,                                
        CASE                                
         WHEN @OrderBy = 'Score'                                
          AND @SortBy = 'DESC'                                
         THEN Score      
        END DESC       
   --ORDER BY TalentShowcaseCreatedDate DESC, TalentShowcase DESC , CASE WHEN PriorityID = 1 and (CallConfirmed is null OR CallConfirmed = 0) THEN                       
   -- PriorityID                      
   --WHEN PriorityID = 1 and CallConfirmed >0 THEN                       
   -- CallConfirmed                      
   --WHEN PriorityID <> 1 THEN                       
   -- PriorityID                       
   --END, ActionTakenDate DESC                       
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

