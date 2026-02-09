   
      
CREATE PROCEDURE [dbo].[Beta_usp_CandidateMatches_NotSubmitted]          
 /*          
Author  : Haresh Kyada          
Created On : 28/08/2015          
Description : Usp_CandidateMatches_NotSubmitted details...............          
Parameters : EXEC  [dbo].[Beta_usp_CandidateMatches_NotSubmitted]          
    @PageNo = 1,          
    @PageSize = 50,          
    @ActionID =8,          
    @RequirementID=123008            
    ,@Search =null           
    ,@CompanyID=1          
    
| 1     | Haresh Kyada| 21-AUG-2025  | RangamWorks Group policy apply for role      
2.  Sunil Jadhav       10-Sept-2025    Hide RW Candidate due to security reasons  
*/          
@PageNo INT = 1          
,@PageSize INT = 10          
,@ActionID INT =8          
,@RequirementID INT =NULL          
,@Search VARCHAR(2000)=NULL          
,@CompanyID TINYINT=0    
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
  IF (@Search='' OR @Search IS NULL)          
   BEGIN           
    SET @Search='""'          
   END          
          
  IF @PageSize IS NULL          
   SET @PageSize = 10          
          
  DECLARE @firstRecord INT          
          
  SET @firstRecord = (@pageNo - 1) * @pageSize          
          
  SELECT COUNT(S.SelectionID) OVER () TotalCount          
   ,ISNULL(ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL),cm.CandidateID) AS CandidateName          
   ,CM.Home          
   ,CM.Mobile          
   ,CM.Fax          
   ,CM.Work          
   ,CM.WorkExt          
   ,ms.ActionTakenDate          
   ,UM.DisplayUserName AS SubmittedBy          
   ,S.RequirementID          
   ,S.CandidateID          
   ,S.SelectionID          
   ,nTxn.NotSubmittedID          
   ,nTxn.NotSubmittedComment          
   ,CandidateFlagStatus=CF.candidateID          
   ,CCF.UnSubscribedSMS          
   ,IsHired=CASE WHEN Hired.CandidateID>0 THEN 1 ELSE 0 END          
   ,CallConfirmed=(SELECT MAX(CC.templateId) FROM CandidateCallConversationTxn cct WITH (NOLOCK)           
        LEFT JOIN CallConversation cc WITH (NOLOCK) ON cc.CallConversationID=cct.CallConversationID              
       WHERE cct.CandidateID= S.CandidateID           
        AND cct.RequirementID=s.RequirementID                  
    )             
   ,Veterans=(SELECT MAX(PortalID) FROM CandidatePortal WITH (NOLOCK) WHERE PortalNameID=12 AND CandidateID=CM.CandidateID)           
  FROM Selection S WITH (NOLOCK)          
   INNER JOIN SingleSelection SS WITH (NOLOCK)           
    ON ss.SelectionID = S.SelectionID          
   INNER JOIN MultipleSelection MS WITH (NOLOCK)           
    ON S.SelectionID = Ms.SelectionID          
   INNER JOIN CandidateMaster CM WITH (NOLOCK)           
    ON S.CandidateID = CM.CandidateID          
   LEFT OUTER Join CandidateResume CR WITH(NOLOCK) ON  CR.CandidateID = CM.CandidateID        
   INNER JOIN UserMaster UM WITH (NOLOCK)           
    ON um.UserID = Ms.UserID          
   INNER JOIN NotSubmittedMaster nTxn WITH (NOLOCK)           
    ON nTxn.MultipleSelectionID= MS.MultipleSelectionID             
   LEFT JOIN Beta_vw_FlagCandidateList CF WITH (NOLOCK) ON CF.CandidateID = CM.CandidateID LEFT JOIN Beta_vw_Candidate_Flags CCF WITH (NOLOCK)           
    ON CCF.CandidateID = s.CandidateID           
   LEFT JOIN Beta_vw_HiredCandidateList Hired WITH(NOLOCK)           
    ON Hired.CandidateID = CM.CandidateID          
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
     OR Contains(CR.ResumeContent,@Search)        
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

