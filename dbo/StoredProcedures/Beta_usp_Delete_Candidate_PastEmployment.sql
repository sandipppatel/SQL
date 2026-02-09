CREATE PROCEDURE [Beta_usp_Delete_Candidate_PastEmployment]   
--==================================================  
 --Author  : Haresh Kyada  
 --Created ON. : 22/01/2018  
 --Description : Delete past employment for individual candidate  
 --Parameter  : exec [Beta_usp_Delete_Candidate_PastEmployment] @CandidateID=97   
--==================================================  
 @CompanyID TINYINT=0  
 ,@CandidatePastEmploymentID INT=0  
   
AS  
BEGIN  
 BEGIN TRY  
  UPDATE [dbo].[CandidatePastEmployment]    
  SET IsActive=0  
  WHERE CandidatePastEmploymentID=@CandidatePastEmploymentID  
   AND CompanyID =@CompanyID  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

