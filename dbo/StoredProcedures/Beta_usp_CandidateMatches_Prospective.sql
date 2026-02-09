
CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_Prospective]    
 /*    
Author  : Haresh Kyada    
Created On : 22/10/2018    
Description : CandidateMatches Prospective details...............    
Parameters : EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,700,1,32687,'""',0       
     EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,50,1,25378,N'DEN'    
     EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,50,1,42872      
       
Note  :  @RequirementID is compulsory. If RequirementID is null or '' or 0 then No Result is shown.    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,50,1,NULL,'sumit'    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,50,1,33222,null    
   EXEC  [dbo].[Beta_usp_CandidateMatches_Prospective] 1,50,1,46103,null,NULL,1    
  
| 1     | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role          
*/    
@PageNo INT = 1    
,@PageSize INT = 20    
,@ActionID INT  =2    
,@RequirementID INT  =null    
,@Search VARCHAR(2000)='""'    
,@FilterBy BIT =NULL    
,@CompanyID TINYINT=NULL  
,@UserID INT=NULL  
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
    
  SELECT COUNT(1) OVER () TotalCount,* from    
   (Select     
   ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName    
   ,CM.Home    
   ,CM.Mobile    
   ,CM.Fax    
   ,CM.Work    
   ,CM.WorkExt    
   ,ms.ActionTakenDate    
   ,PayRateToCandidate =     
       nullif(convert(varchar,PRSM.Amount) + '/'+ PT.PayRateTypeText,'')    
   ,UM.DisplayUserName AS SubmittedBy    
   ,CM.CandidateID    
   ,S.RequirementID    
   ,S.SelectionID    
   ,prsM.ProspectiveID     
   ,IsFrontierCRA = case when FCRA.SelectionID IS NULL AND rm.ClientID= 29  then 0 else 1 end    
   ,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)     
    LEFT JOIN CallConversation cc WITH (NOLOCK)     
     ON cc.CallConversationID=cct.CallConversationID        
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID     
    )      
   as CallConfirmed     
   ,(SELECT MAX(ms.MultipleSelectionID) from MultipleSelection MS WITH (NOLOCK)     
        inner join Selection Sinner WITH (NOLOCK) ON Sinner.SelectionID=Ms.SelectionID    
        inner join SubmissionTXN ST WITH (NOLOCK) ON st.MultipleSelectionID=ms.MultipleSelectionID    
        inner join SubmissionMaster SM WITH (NOLOCK) ON SM.SubmissionID=ST.SubmissionID    
       where Sinner.CandidateID=S.CandidateID and Ms.ActionTaken=3 and sm.SubmissionStatus=2 and ms.ActionTakenDate<GETDATE()    
    )      
   as PreviousSubmittedConfirmed    
   ,CandidateFlagStatus=CCF.candidateID    
   ,(select max(PortalID) from CandidatePortal WITH (NOLOCK) where PortalNameID=12 And CandidateID=CM.CandidateID) as Veterans      
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end    
   ,ISNULL(VM.VisaName,' -- ') AS VisaStatus    
   ,( CASE WHEN EXISTS (SELECT 1 FROM CandidatePortal CP1  WITH (NOLOCK) WHERE CP1.PortalNameID in (19) And CP1.CandidateID = S.CandidateID)    
        THEN 1 ELSE 0 END    
   ) as IsCandidateFromCareerSite    
   ,cf.UnSubscribedSMS       
  FROM Selection S WITH (NOLOCK)    
  INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = S.SelectionID    
  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID    
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID      
  LEFT JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID=CCT.CandidateID    
  LEFT JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID      
  LEFT JOIN CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID    
      
  INNER JOIN RequirementMaster RM WITH (NOLOCK)ON S.RequirementID = RM.RequirementID    
  INNER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID= MS.MultipleSelectionID    
  INNER JOIN ProspectiveMaster prsM WITH (NOLOCK) ON prsM.ProspectiveID= pTxn.ProspectiveID    
  INNER JOIN PayRateTypeMaster PT WITH (NOLOCK) ON PT.PayRateTypeID= prsM.PayRateID    
  LEFT JOIN CandidateCRA FCRA WITH(NOLOCK) ON FCRA.SelectionID = s.SelectionID    
      
  LEFT JOIN Beta_vw_Candidate_Flags CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID    
  LEFT JOIN Beta_vw_FlagCandidateList CCF WITH (NOLOCK) ON CCF.CandidateID = CM.CandidateID    
  LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)     
   ON Hired.CandidateID = CM.CandidateID    
      
  LEFT JOIN CandidateVisa CV WITH (NOLOCK) ON CV.CandidateID = CM.CandidateID    
  LEFT JOIN VisaMaster VM WITH (NOLOCK) ON VM.VisaID = CV.VisaID    
    
  WHERE SS.ActionID =@ActionID     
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
          
  ORDER BY     
   mmss.ActionTakenDate DESC Offset @firstRecord ROWS       
  FETCH NEXT @pageSize rows ONLY;      
  SET NOCOUNT OFF    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

