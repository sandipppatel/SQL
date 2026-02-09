
CREATE PROCEDURE[Usp_SC_JobSeeker_Get_SupportProviderConnectionTxn]    
-- =============================================    
-- Author:  Shilpa Kulkarni  
-- Create date: 16-08-2024   
-- Description: Get Candidate Support Provider Connection Detail    
-- =============================================    
@CandidateID INT = 0    
AS    
BEGIN    
SET NOCOUNT ON;    
 BEGIN TRY    
  DECLARE @SupportProviderID  INT = 0;    
  SELECT     
   1 as HasProvider    
   ,CCM.IsActive    
   ,CCM.StatusID    
   ,CCM.IsProviderEditMyProfile    
     ,CM.SupportProviderID
   ,CM.SupportProviderName    
  FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)    
  INNER JOIN SupportProviderMaster CM WITH (NOLOCK) ON CCM.SupportProviderID = CM.SupportProviderID    
  WHERE CandidateID = @CandidateID AND StatusID IN (1,2)    
  ORDER BY CCM.IsActive DESC, CCM.SupportProviderCandidateConnectionID DESC    
      
  SET @SupportProviderID = (SELECT TOP 1   SupportProviderID    
  FROM SupportProviderCandidateConnection CCM WITH (NOLOCK)    
  WHERE CandidateID = @CandidateID AND StatusID IN (1,2)    
  ORDER BY CCM.IsActive DESC, CCM.SupportProviderID DESC)    
    
  SELECT UserID    
  FROM  SupportProviderCandidateAssignTxn  gnTxn WITH (NOLOCK)    
  WHERE CandidateID = @CandidateID AND SupportProviderID = @SupportProviderID;    
    
 END TRY    
 BEGIN CATCH         
     EXEC uspErrorHandling;    
 END CATCH;    
SET NOCOUNT OFF;    
END

GO

