
    
       
  
CREATE View [dbo].[vw_SC_SupportProviderCandidate_WithInEligible]      
/*      
 -- =============================================      
 -- Author  : Suchit      
 -- Create date : 19.01.2026     
 -- Description : Clone - vw_SC_SupportProviderCandidate  
 -- =============================================      
*/    
AS    
SELECT DISTINCT SCC.CandidateID, SupportProviderID      
FROM SupportProviderCandidateConnection SCC WITH (NOLOCK)    
INNER JOIN vw_RW_ValidCandidates_WithInEligible RW ON SCC.CandidateID = RW.CandidateID

GO

