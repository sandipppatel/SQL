
    
    
CREATE VIEW [dbo].[vw_RW_ValidCandidates_WithInEligible]      
 -- =============================================        
 -- Author  : Suchit Khunt   
 -- Create date : 19.01.2026     
 -- Description : Clone -    vw_RW_ValidCandidates  
 -- =============================================        
     
 -- =============================================        
AS      
WITH SupportedStateCTE AS (      
 SELECT SM.StateID      
  , SM.StateName       
  , StateAlias = TM.SiteName      
  FROM TenantMaster TM WITH (NOLOCK)       
 INNER JOIN StateMaster SM WITH (NOLOCK) ON SM.StateID = TM.StateId      
 WHERE SM.CountryID = 1       
  AND TM.IsActive = 1      
)      
SELECT CM.CandidateID      
 , CM.FirstName      
 , CM.LastName      
 , CM.Email      
 , CM.CreatedDate      
 , CM.ProfileUpdateDateByCandidate      
 , CM.TenantMasterID      
 , SiteName = CASE WHEN SS.StateAlias IS NOT NULL THEN SS.StateAlias ELSE 'Others' END      
 , [Portal] = TM.SiteName      
 , ss.StateID      
 , CM.LinkID      
FROM CandidateMaster CM      
INNER JOIN vw_CandidateBasicDetail VW ON CM.CandidateID = VW.CandidateID      
INNER JOIN SupportedStateCTE SS ON VW.StateID = SS.StateID      
LEFT JOIN TenantMaster TM ON CM.TenantMasterID = TM.TenantMasterID     
WHERE NOT EXISTS (      
 SELECT 1 FROM CandidateFlag CF WHERE CF.CandidateID = CM.CandidateID AND FlagID IN (4,8,14,29,30)      
)

GO

