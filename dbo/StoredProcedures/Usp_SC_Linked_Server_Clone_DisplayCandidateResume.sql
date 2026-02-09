
CREATE PROCEDURE [dbo].[Usp_SC_Linked_Server_Clone_DisplayCandidateResume]    
-- =============================================    
-- Author:  Haresh Kyada    
-- Create date: 19 JUNE 2025    
-- Description: clone the candidate data    
-- =============================================    
@LinkID AS UNIQUEIDENTIFIER = NULL,    
@DCR_LinkID UNIQUEIDENTIFIER = NULL,    
@DCR_HTMLResumeContent varchar(MAX)=NULL,  
@CompanyID INT =1    
AS    
BEGIN    
 SET NOCOUNT ON;    
 BEGIN TRY    
  DECLARE @CandidateID AS INT,@DisplayCandidateResumeID INT;    
  
 SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID  
  SELECT @DisplayCandidateResumeID=DisplayCandidateResumeID FROM DisplayCandidateResume WITH(NOLOCK) WHERE LinkID=@DCR_LinkID  AND CandidateID=@CandidateID  
  -- ================================================================================    
  -- Candidate Resume display     
      
  -- ================================================================================    
  IF(@CandidateID>0)    
   BEGIN    
    IF (@DCR_LinkID IS NOT NULL)    
     BEGIN    
      IF (@DisplayCandidateResumeID=0 OR @DisplayCandidateResumeID IS NULL)    
       BEGIN    
        INSERT INTO DisplayCandidateResume (CandidateID,HTMLResumeContent,CompanyID,LinkID)    
        VALUES (@CandidateID,@DCR_HTMLResumeContent,@CompanyID,@DCR_LinkID);    
       END;    
      ELSE         
       BEGIN    
        UPDATE DisplayCandidateResume    
        SET HTMLResumeContent = @DCR_HTMLResumeContent     
        WHERE LinkID = @DCR_LinkID   AND CandidateID=@CandidateID  
       END;    
     END;    
   END      
 END TRY    
 BEGIN CATCH      
  EXEC uspErrorHandling;    
 END CATCH;    
 SET NOCOUNT OFF;    
END

GO

