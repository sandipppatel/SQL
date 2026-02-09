
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_CandidatesType]  
-- =============================================  
-- Author:  Shilpa Kulkrni  
-- Create date: 30-Aug-2024  
-- Description: Get all location with count for candidate  
-- EXEC Usp_SC_SupportProvider_GetAll_CandidatesType 1  
-- =============================================  
@SupportProviderID AS INT = 0  
AS  
BEGIN  
 BEGIN TRY  
   SET NOCOUNT ON;  
      
  IF(@SupportProviderID IS NOT NULL)  
       BEGIN       
          
        ;with result as(          
         SELECT DISTINCT   
          Cand.CandidateID  
         FROM CandidateMaster Cand  WITH (NOLOCK)   
         INNER JOIN SupportProviderCandidateAssignTxn CAT  WITH (NOLOCK) ON CAT.CandidateID = Cand.CandidateID                  
         WHERE CAT.SupportProviderID =  @SupportProviderID AND CAT.IsCandidateAssignActive = 1  
          )    
  
  SELECT       
    Count(temp.CandidateID)  AS [Count]  
   FROM CandidateMaster VCA  
  INNER JOIN result As temp WITH (NOLOCK)   
   ON temp.CandidateID = VCA.CandidateID   
     
  WHERE  VCA.ClientID IS NOT NULL   
   --Group BY VCA.CandidateID ORDER BY Count(VCA.CandidateID) DESC  
    
   END  
   SET NOCOUNT OFF;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
    END CATCH;  
END

GO

