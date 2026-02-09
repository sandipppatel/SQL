    
CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_Withdraw]      
-- Author : Haresh Kyada      
-- Created On : 28/08/2015      
-- Description : Beta_usp_CandidateMatches_Withdraw details...............      
-- Parameters : EXEC  [dbo].[Beta_usp_CandidateMatches_Withdraw] @PageNo = 1, @PageSize = 50, @ActionID =10,@RequirementID=7560,@Search =null        
      
      
-- SrNo.  UpdatedDate           UpdatedBy            Description      
-- 1.  22-FEB-2024        Shailesh Desai    CAB ID 10229 Added CallConfirmed in Select      
-- 2     | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role   
-- 3.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
-- 4. 01-OCT-2025 Haresh Kyada remove linkid null condition not required (previous chnages updated --3)  
@PageNo INT = 1      
,@PageSize INT = 20      
,@ActionID INT =10      
,@RequirementID INT  =null      
,@Search VARCHAR(2000)='""'      
,@CompanyID TINYINT=NULL    
,@UserID INT=null    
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
  IF (@Search='' OR @Search IS NULL)      
   BEGIN       
    SET @Search='""'      
   END      
         
  IF @PageSize IS NULL      
   SET @PageSize = 10      
      
  DECLARE @firstRecord INT      
      
  SET @firstRecord = (@pageNo - 1) * @pageSize      
      
  SELECT      
   wTxn.WithdrawID      
   ,wTxn.WithdrawComment      
   ,ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),cm.CandidateID ) AS CandidateName      
   ,CM.Home      
   ,CM.Mobile      
   ,CM.Fax      
   ,CM.Work      
   ,CM.WorkExt      
   ,ms.ActionTakenDate      
   ,SubmittedBy=um.DisplayUserName      
   ,S.RequirementID      
   ,cm.CandidateID      
   ,S.SelectionID         
   --,CallConfirmed=(SELECT MAX(CC.TemplateID) FROM CandidateCallConversationTxn cct WITH (NOLOCK)       
   --     LEFT JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID          
   --    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID             
   --     )--Confirmed for this requirement      
      
,(SELECT MAX(cc.templateId) from CandidateCallConversationTxn cct WITH (NOLOCK)       
    LEFT JOIN CallConversation cc WITH (NOLOCK)       
     ON cc.CallConversationID=cct.CallConversationID          
    WHERE cct.CandidateID= S.CandidateID and cct.RequirementID=s.RequirementID           
    ) as CallConfirmed      
   ,CandidateFlagStatus=CCF.candidateID      
   ,cf.UnSubscribedSMS         
   ,Veterans=(SELECT MAX(PORTALID) FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID=12 AND CandidateID=CM.CandidateID)      
   ,IsHired=case when Hired.CandidateID>0 then 1 else 0 end       
   ,COUNT(S.SelectionID) OVER () TotalCount       
  FROM Selection S WITH (NOLOCK)      
   INNER JOIN SingleSelection SS WITH (NOLOCK)      
    ON ss.SelectionID = S.SelectionID      
   INNER JOIN MultipleSelection MS WITH (NOLOCK)       
    ON S.SelectionID = Ms.SelectionID      
   INNER JOIN CandidateMaster CM WITH (NOLOCK)       
    ON S.CandidateID = CM.CandidateID      
   LEFT OUTER Join CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID      
   INNER JOIN WithdrawMaster wTxn WITH (NOLOCK)       
    ON wTxn .MultipleSelectionID= MS.MultipleSelectionID       
   LEFT JOIN MultipleSelection subMS WITH (NOLOCK)      
    ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3      
   LEFT JOIN UserMaster UM WITH (NOLOCK)       
    ON um.UserID = subMS.UserID       
   LEFT JOIN Beta_vw_Candidate_Flags CF WITH (NOLOCK)       
    ON CF.CandidateID = s.CandidateID      
   LEFT JOIN Beta_vw_FlagCandidateList CCF WITH (NOLOCK)       
    ON CCF.CandidateID = s.CandidateID      
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)       
    ON Hired.CandidateID = s.CandidateID      
  WHERE S.CompanyID=@CompanyID      
   AND SS.ActionID = @ActionID      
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
      (      
       CONTAINS(( cm.FirstName,      
         cm.LastName,      
         cm.Email,      
         cm.Home,      
         cm.Work,      
         cm.Mobile,      
         cm.Mobile      
       ),@SEARCH)      
      OR EXISTS            
       (Select 1 from CandidateResume CR WITH (NOLOCK)       
        LEFT JOIN ResumeSkills RS WITH(NOLOCK)       
         ON RS.ResumeID = CR.ResumeID      
        LEFT JOIN SkillDetail SD WITH(NOLOCK)      
         ON SD.SkillsID = RS.SkillsID      
        LEFT JOIN SkillMaster SM WITH(NOLOCK)      
         ON  SM.SkillID = SD.SkillID      
         WHERE CONTAINS(SkillName, @SEARCH)      
         and CR.CandidateID = CM.CandidateID)      
            
            
      OR             
       CONTAINS(DisplayUserName, @Search )      
       OR       
      Contains(CR.ResumeContent,@Search)        
      )      
     )      
     OR       
      (      
       (@SEARCH = '""' or @SEARCH is null) and 1=1      
      )      
     )        
      
  ORDER BY MS.ActionTakenDate DESC Offset @firstRecord ROWS      
      
  FETCH NEXT @pageSize rows ONLY;      
      
  SET NOCOUNT OFF      
 END TRY      
      
 BEGIN CATCH      
  EXEC uspErrorHandling      
 END CATCH;      
END

GO

